# frozen_string_literal: true
require 'nokogiri'

module Maglev
  # Splits HTML into size-bounded chunks without breaking tag structure.
  # - Keeps <h1>.. <h4> with following <p> nodes (configurable).
  # - If a single node is too large, splits its text by sentences and re-wraps
  #   with the same tag+attributes so the structure is preserved.
  #
  # Usage:
  #   chunks = Maglev::HtmlChunker.new(max_chars: 10_000).chunk(html)
  #
  class HtmlChunker
    DEFAULT_ALLOWED = %w[p h1 h2 h3 h4].freeze

    def initialize(max_chars:, allowed_tags: DEFAULT_ALLOWED, keep_headings_with_paragraphs: true)
      @max_chars = max_chars
      @allowed_tags = allowed_tags
      @keep_headings_with_paragraphs = keep_headings_with_paragraphs
    end

    # Returns an array of HTML fragments (Strings).
    def chunk(html)
      return [] if html.nil?
      doc = Nokogiri::HTML::DocumentFragment.parse(html)

      allowed_nodes = doc.children.select { |n| n.element? && @allowed_tags.include?(n.name) }
      stray_text_nodes = doc.children.select { |n| n.text? && n.text.strip.present? }

      blocks = build_blocks(allowed_nodes)

      chunks = assemble_chunks(blocks)

      # Pre-/append stray text nodes if your RTE occasionally emits them
      unless stray_text_nodes.empty?
        stray = stray_text_nodes.map(&:to_html).join
        if stray.strip.present?
          if chunks.empty? || (stray.length + chunks.first.length) > @max_chars
            chunks.unshift(stray)
          else
            chunks[0] = stray + chunks[0]
          end
        end
      end

      chunks
    end

    private

    def build_blocks(nodes)
      return nodes.map { |n| [n] } unless @keep_headings_with_paragraphs

      blocks = []
      buffer = []

      nodes.each do |node|
        if heading?(node)
          blocks << buffer unless buffer.empty?
          buffer = [node]
        else
          buffer << node
        end
      end

      blocks << buffer unless buffer.empty?
      blocks = nodes.map { |n| [n] } if blocks.empty?
      blocks
    end

    def assemble_chunks(blocks)
      chunks = []
      current_nodes = []
      current_len = 0

      blocks.each do |block|
        block_html = serialize_nodes(block)

        if block_html.length <= @max_chars
          if (current_len + block_html.length) <= @max_chars
            current_nodes << block
            current_len += block_html.length
          else
            chunks << serialize_nodes(current_nodes.flatten) unless current_nodes.empty?
            current_nodes = [block]
            current_len = block_html.length
          end
        else
          # Split inside the block by sentences while preserving tags
          split_slices = split_block_by_sentences(block)
          split_slices.each do |slice_html|
            if (current_len + slice_html.length) <= @max_chars
              current_nodes << Nokogiri::HTML::DocumentFragment.parse(slice_html).children
              current_len += slice_html.length
            else
              chunks << serialize_nodes(current_nodes.flatten) unless current_nodes.empty?
              current_nodes = [Nokogiri::HTML::DocumentFragment.parse(slice_html).children]
              current_len = slice_html.length
            end
          end
        end
      end

      chunks << serialize_nodes(current_nodes.flatten) unless current_nodes.empty?
      chunks
    end

    def split_block_by_sentences(block_nodes)
      slices = []
      block_nodes.each do |node|
        html = node.to_html
        # If wrapper+attrs are heavy, we still respect @max_chars.
        if html.length <= @max_chars
          slices << html
          next
        end

        # Need to split inside the node.
        text = node.text.to_s
        if text.strip.length <= 0
          # No text to split; still return wrapped empty node to preserve structure
          slices << wrap_in_same_tag(node, text)
          next
        end

        sentences = naive_sentence_split(text)
        buffer_text = ''

        sentences.each do |sent|
          candidate = buffer_text.empty? ? sent : "#{buffer_text} #{sent}"
          if wrap_in_same_tag(node, candidate).length <= @max_chars
            buffer_text = candidate
          else
            slices << wrap_in_same_tag(node, buffer_text) unless buffer_text.empty?
            buffer_text = sent
          end
        end

        slices << wrap_in_same_tag(node, buffer_text) unless buffer_text.empty?
      end

      coalesce_slices(slices)
    end

    def coalesce_slices(slices)
      out = []
      cur = ''
      slices.each do |s|
        if cur.empty?
          cur = s
        elsif (cur.length + s.length) <= @max_chars
          cur += s
        else
          out << cur
          cur = s
        end
      end
      out << cur unless cur.empty?
      out
    end

    def heading?(node)
      %w[h1 h2 h3 h4].include?(node.name)
    end

    def serialize_nodes(nodes)
      return '' if nodes.nil? || nodes.empty?
      nodes.map(&:to_html).join
    end

    def wrap_in_same_tag(original_node, inner_text)
      frag = Nokogiri::HTML::DocumentFragment.parse('')
      new_node = Nokogiri::XML::Node.new(original_node.name, frag)
      original_node.attribute_nodes.each { |attr| new_node.set_attribute(attr.name, attr.value) }
      new_node.children = Nokogiri::XML::Text.new(inner_text, frag)
      new_node.to_html
    end

    # Lightweight sentence tokenizer: keeps ., !, ? with the sentence
    # and avoids over-splitting short texts (fast path).
    def naive_sentence_split(text)
      return [text] if text.length < 1_000
      text.scan(/[^.!?]+[.!?]+(?:\s+|$)|[^.!?]+$/).map(&:strip).reject(&:empty?)
    rescue
      [text]
    end
  end
end
