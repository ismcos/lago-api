# frozen_string_literal: true

module Quotes
  class CloneService < BaseService
    attr_reader :quote

    def initialize(quote:)
      @quote = quote
      super
    end

    def call
      return result.forbidden_failure! unless License.premium?
      return result.not_found_failure!(resource: "quote") unless quote
      return result.validation_failure!(errors: {quote: ["cloning_disallowed"]}) unless clonable?(quote:)

      result.quote = clone(quote:)
      result
    rescue ActiveRecord::RecordInvalid => e
      result.record_validation_failure!(record: e.record)
    end

    private

    def clonable?(quote:)
      return false if quote.approved?
      return false if quote.organization.quotes.where(
        sequential_id: quote.sequential_id,
        version: (quote.version + 1)..
      ).exists?

      true
    end

    def clone(quote:)
      Quote.transaction do
        cloned = next_version(quote:)
        void!(quote:)

        return cloned
      end
    end

    def next_version(quote:)
      quote.dup.tap do |cloned|
        cloned.status = :draft
        cloned.version += 1
        cloned.save!
      end
    end

    def void!(quote:)
      Quotes::VoidService.new(quote:, reason: :superseded).call
    end
  end
end
