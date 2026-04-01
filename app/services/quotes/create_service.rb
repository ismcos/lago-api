# frozen_string_literal: true

module Quotes
  class CreateService < BaseService
    attr_reader :organization, :customer, :params

    def initialize(organization:, customer:, params:)
      @organization = organization
      @customer = customer
      @params = params

      super
    end

    def call
      return result.forbidden_failure! unless License.premium?
      return result.not_found_failure!(resource: "organization") unless organization
      return result.not_found_failure!(resource: "customer") unless customer

      create_params = params.slice(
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
      result.quote = organization.quotes.create!(
        customer:,
        **create_params
      )
      result
    rescue ActiveRecord::RecordInvalid => e
      result.record_validation_failure!(record: e.record)
    end
  end
end
