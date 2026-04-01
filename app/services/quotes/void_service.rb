# frozen_string_literal: true

module Quotes
  class VoidService < BaseService
    attr_reader :quote, :reason

    def initialize(quote:, reason:)
      @quote = quote
      @reason = reason
      super
    end

    def call
      return result.forbidden_failure! unless License.premium?
      return result.not_found_failure!(resource: "quote") unless quote
      return result.validation_failure!(errors: {quote: ["incorrect_void_reason"]}) unless is_valid?(reason)
      return if quote.voided? && reason.present? && (quote.void_reason == reason.to_s)

      quote.update!(
        status: :voided,
        void_reason: reason,
        share_token: nil
      )
      result.quote = quote
      result
    rescue ActiveRecord::RecordInvalid => e
      result.record_validation_failure!(record: e.record)
    end

    private

    def is_valid?(reason)
      return false if reason.blank?

      Quote::VOID_REASONS.has_key?(reason.to_sym)
    end
  end
end
