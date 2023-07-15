# This is a workaround for the rails issue described in
# https://github.com/rails/rails/issues/17368. If you use this,
# make sure you understand its code and what it does and what it
# doesn't.
#
# See below for an example.

# lib/lazy_ids.rb (i.e.)
module LazyIds
  extend ActiveSupport::Concern

  included do
    after_save :persist_lazy_ids
  end

  def persist_lazy_ids
    return unless @_lazy_ids

    @_lazy_ids.each do |association, ids|
      send(:"eager_#{association.to_s.singularize}_ids=", ids)
    end
    @_lazy_ids = {}
  end

  module ClassMethods
    def lazy_ids(association)
      alias_method :"eager_#{association.to_s.singularize}_ids=", :"#{association.to_s.singularize}_ids="

      define_method "#{association.to_s.singularize}_ids=" do |ids|
        @_lazy_ids ||= {}
        @_lazy_ids[association] = ids
      end

      define_method association.to_s do
        # return if @lazy_ids.nil? || @lazy_ids[association].blank?
        # return super() unless @_lazy_ids && @_lazy_ids[association]
        return super() unless @_lazy_ids && @_lazy_ids[association]

        if @_lazy_ids[association].first.empty?
          # remove first empty string -> issue from administrate
          @_lazy_ids[association].shift
        end
        return self.class.reflect_on_association(association).klass.find(@_lazy_ids[association])
      end
    end
  end
end
