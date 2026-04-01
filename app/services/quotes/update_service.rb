# frozen_string_literal: true

module Quotes
  class UpdateService < BaseService
    attr_reader :quote, :params

    def initialize(quote:, params:)
      @quote = quote
      @params = params
      super
    end

    def call
      return result.forbidden_failure! unless License.premium?
      return result.not_found_failure!(resource: "quote") unless quote
      return result.validation_failure!(errors: {quote: ["editing_disallowed"]}) unless editable?(quote:)

      update_params = params.slice(
        :auto_execute,
        :backdated_billing,
        :billing_items,
        :commercial_terms,
        :contacts,
        :content,
        :currency,
        :description,
        :execution_mode,
        :internal_notes,
        :legal_text,
        :metadata,
        :order_type
      )
      quote.update!(update_params)

      result.quote = quote
      result
    rescue ActiveRecord::RecordInvalid => e
      result.record_validation_failure!(record: e.record)
    end

    private

    def editable?(quote:)
      quote.draft?
    end
  end
end
