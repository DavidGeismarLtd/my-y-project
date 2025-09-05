# frozen_string_literal: true
require 'maglev/translate_page'
require 'maglev/fetch_site'
require 'nokogiri'

module Maglev
  class TranslatePageService < ::Maglev::TranslatePage
    MAX_CHARS_PER_CHUNK = 10_000 # tune for your infra/timeouts; ~8–12k chars is usually safe
    OPENAI_TIMEOUT_SECS = 120
    OPENAI_MAX_RETRIES  = 2
    SLEEP_BETWEEN_RETRIES = 1.0

    # Public method to translate text (HTML or plain)
    def translate_text(text)
      return '' if text.blank?

      # If there are no tags at all, just translate normally
      unless text.include?('<')
        return translate_with_retries(text)
      end

      chunks = chunk_html_safely(text, max_chars: MAX_CHARS_PER_CHUNK)

      translated_chunks = chunks.map do |chunk|
        translate_with_retries(chunk)
      end

      translated_chunks.join
    rescue StandardError => e
      Rails.logger.error("[Maglev::TranslatePageService] translate_text failed: #{e.message}")
      ''
    end

    protected

    # -------------------------
    # OpenAI call + retries
    # -------------------------
    def translate_with_retries(text)
      attempts = 0
      begin
        attempts += 1
        translate_with_openai(text)
      rescue StandardError => e
        raise if attempts > OPENAI_MAX_RETRIES
        Rails.logger.warn("[Maglev::TranslatePageService] retrying after error: #{e.message}")
        sleep SLEEP_BETWEEN_RETRIES
        retry
      end
    end

    def translate_with_openai(text)
      response = openai_client.chat(
        parameters: {
          model: 'gpt-4o-mini',
          messages: [
            { role: 'system', content: 'You are a helpful translator.' },
            { role: 'user', content: translation_prompt(locale, text) }
          ]
        }
      )
      extract_translation(response)
    rescue StandardError => e
      Rails.logger.error("[Maglev::TranslatePageService] Translation failed: #{e.message}")
      ''
    end

    def extract_translation(response)
      response.dig('choices', 0, 'message', 'content').to_s.strip
    end

    def translation_prompt(target_locale, text)
      <<~PROMPT
        You are a professional translator.
        Translate the following text into **#{target_locale}**.

        ## Rules
        1. **Preserve all HTML structure** exactly as in the input.
           - Do not remove, modify, or translate HTML tags or attributes.
           - Only translate the **visible text content** inside the tags.
        2. If the text **does not** contain HTML tags, translate it normally.
        3. **Do not explain** your translation or add extra text.
           - Return only the translated text.
        4. If the input contains **only special characters** or is an **empty string**, return it exactly as received.
        5. Keep punctuation, whitespace, and line breaks intact.
        6. Return **plain text only**. No code fences, no surrounding quotes, no explanations.
        ## Examples
        **Input:** `<p>This is a paragraph</p>`
        **Output:** `<p>C'est un paragraphe</p>`

        **Input:** `This is a paragraph`
        **Output:** `C'est un paragraphe`

        ## Text to translate
        #{text}
      PROMPT
    end

    def openai_client
      @openai_client ||= OpenAI::Client.new(
        access_token: ENV.fetch('OPENAI_API_KEY', nil),
        request_timeout: OPENAI_TIMEOUT_SECS
      )
    end

    # -------------------------
    # Chunking (HTML-safe)
    # -------------------------
    # Produces an array of HTML fragments consisting only of whole <p>, <h1>.. <h4> blocks,
    # except when a single node exceeds max_chars—in which case we split *inside* the node
    # by sentences but re-wrap with the original tag so structure is preserved.
    def chunk_html_safely(html, max_chars:)
      # Treat as a fragment so we can handle multiple top-level nodes
      doc = Nokogiri::HTML::DocumentFragment.parse(html)

      allowed = %w[p h1 h2 h3 h4]
      nodes = doc.children.select { |n| n.element? && allowed.include?(n.name) }

      # If the editor sometimes emits text nodes (e.g., stray whitespace), preserve them
      stray_text_nodes = doc.children.select { |n| n.text? && n.text.strip.present? }

      # Build chunks from allowed block nodes, keep headings with following paragraphs when possible
      chunks = []
      current = []
      current_len = 0

      # Convert nodes into logical blocks (heading + its following paragraphs until next heading)
      blocks = []
      buffer = []

      nodes.each_with_index do |node, idx|
        if heading?(node)
          # flush previous block
          blocks << buffer unless buffer.empty?
          buffer = [node]
        else
          buffer << node
        end
      end
      blocks << buffer unless buffer.empty?

      # If there were no headings, treat each node as its own block
      blocks = nodes.map { |n| [n] } if blocks.empty?

      # Now assemble chunks by adding whole blocks until we approach max_chars
      blocks.each do |block|
        block_html = serialize_nodes(block)

        if block_html.length <= max_chars
          if (current_len + block_html.length) <= max_chars
            current << block
            current_len += block_html.length
          else
            chunks << serialize_nodes(current.flatten) unless current.empty?
            current = [block]
            current_len = block_html.length
          end
        else
          # Block is too large; we need to split inside its nodes
          oversized_slices = split_block_by_sentences(block, max_chars: max_chars)
          oversized_slices.each do |slice_html|
            if (current_len + slice_html.length) <= max_chars
              # wrap to DocumentFragment to normalize
              current << Nokogiri::HTML::DocumentFragment.parse(slice_html).children
              current_len += slice_html.length
            else
              chunks << serialize_nodes(current.flatten) unless current.empty?
              current = [Nokogiri::HTML::DocumentFragment.parse(slice_html).children]
              current_len = slice_html.length
            end
          end
        end
      end

      chunks << serialize_nodes(current.flatten) unless current.empty?

      # If stray text nodes exist (unlikely with your RTE), prepend/append them in small chunks
      unless stray_text_nodes.empty?
        pre = stray_text_nodes.map(&:to_html).join
        if pre.strip.present?
          if chunks.empty? || (pre.length + chunks.first.length) > max_chars
            chunks.unshift(pre)
          else
            chunks[0] = pre + chunks[0]
          end
        end
      end

      chunks
    end

    def heading?(node)
      %w[h1 h2 h3 h4].include?(node.name)
    end

    def serialize_nodes(nodes)
      return '' if nodes.nil? || nodes.empty?
      nodes.map(&:to_html).join
    end

    # Splits a too-large block into sentence-sized slices while preserving tag wrappers.
    # Returns array of HTML strings.
    def split_block_by_sentences(block_nodes, max_chars:)
      slices = []
      block_nodes.each do |node|
        if node.text.strip.length <= max_chars
          # If node fits, add as-is (but be mindful of building slices under max_chars)
          add_wrapped_node_to_slices!(slices, node, max_chars)
        else
          # Split text content into sentences and re-wrap in same tag
          sentences = naive_sentence_split(node.text)
          tmp = ''
          sentences.each do |sent|
            if tmp.empty?
              tmp = sent
            elsif (tmp.length + 1 + sent.length) <= max_chars
              tmp << ' ' unless tmp.end_with?(' ')
              tmp << sent
            else
              slices << wrap_in_same_tag(node, tmp)
              tmp = sent
            end
          end
          slices << wrap_in_same_tag(node, tmp) unless tmp.empty?
        end
      end
      # Merge adjacent slices if they still comfortably fit to reduce API calls
      coalesce_slices(slices, max_chars)
    end

    def add_wrapped_node_to_slices!(slices, node, max_chars)
      html = node.to_html
      if html.length > max_chars
        # Rare: large attributes/markup but short text. Fall back to sentence split of inner text.
        sentences = naive_sentence_split(node.text)
        buffer = ''
        sentences.each do |sent|
          candidate = buffer.empty? ? sent : "#{buffer} #{sent}"
          if wrap_in_same_tag(node, candidate).length <= max_chars
            buffer = candidate
          else
            slices << wrap_in_same_tag(node, buffer) unless buffer.empty?
            buffer = sent
          end
        end
        slices << wrap_in_same_tag(node, buffer) unless buffer.empty?
      else
        slices << html
      end
    end

    def coalesce_slices(slices, max_chars)
      out = []
      cur = ''
      slices.each do |s|
        if cur.empty?
          cur = s
        elsif (cur.length + s.length) <= max_chars
          cur += s
        else
          out << cur
          cur = s
        end
      end
      out << cur unless cur.empty?
      out
    end

    # Simple sentence tokenizer. For production, consider a library; this works well enough
    # for chunking and keeps punctuation with the sentence.
    def naive_sentence_split(text)
      text = text.to_s
      return [text] if text.length < 1_000 # short-circuit small pieces to avoid over-splitting
      text.scan(/[^.!?]+[.!?]+(?:\s+|$)|[^.!?]+$/).map(&:strip).reject(&:empty?)
    rescue
      [text]
    end

    def wrap_in_same_tag(original_node, inner_text)
      # Preserve the node name and attributes; only replace its text content
      frag = Nokogiri::HTML::DocumentFragment.parse('')
      new_node = Nokogiri::XML::Node.new(original_node.name, frag)
      original_node.attribute_nodes.each { |attr| new_node.set_attribute(attr.name, attr.value) }
      # Preserve whitespace patterns roughly by not squashing spaces
      new_node.children = Nokogiri::XML::Text.new(inner_text, frag)
      new_node.to_html
    end

    # -------------------------
    # Existing methods unchanged below
    # -------------------------

    def replace_translations_in_all_sections
      [page, site].each do |source|
        begin
          source.sections_translations = JSON.parse(replace_translated_text(source.sections_translations.to_json))
        rescue JSON::ParserError => e
          Rails.logger.info("-----------------------------------------------------------------------")
          Rails.logger.info("Faulty text : #{replace_translated_text(source.sections_translations.to_json)}")
          Rails.logger.info("-----------------------------------------------------------------------")
          Rails.logger.error("[Maglev::TranslatePageService] Failed to parse JSON: #{e.message}")
        end
      end
    end

    def prepare_translate_section(section)
      Rails.logger.info("Preparing to translate section #{section['type']}: #{section.inspect}")
      definition = theme.sections.find(section['type'])
      Rails.logger.info("Section definition: #{definition.inspect}")
      prepare_translate_settings(section, definition)
      prepare_translate_section_blocks(section, definition)
    end
  end
end
