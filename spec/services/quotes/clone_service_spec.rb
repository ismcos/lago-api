# frozen_string_literal: true

require "rails_helper"

RSpec.describe Quotes::CloneService do
  subject(:clone_service) { described_class.new(quote:) }

  let(:quote) { create(:quote) }

  describe ".call" do
    let(:result) { clone_service.call }

    context "when the quote is clonable", :premium do
      it "creates an clone and voids the original quote" do
        expect(result).to be_success
        cloned = result.quote
        expect(cloned.id).not_to eq(quote.id)
        expect(cloned.organization.id).to eq(quote.organization.id)
        expect(cloned.customer.id).to eq(quote.customer.id)
        expect(cloned.sequential_id).to eq(quote.sequential_id)
        expect(cloned.version).to eq(quote.version + 1)
        expect(cloned.number).to eq(quote.number)
        expect(cloned.draft?).to eq(true)

        quote.reload
        expect(quote.voided?).to eq(true)
        expect(quote.void_reason).to eq("superseded")
      end
    end

    context "when the quote is not clonable", :premium do
      before { quote.approved! }

      it "does not create a clone" do
        expect(result).not_to be_success
        expect(result.error).to be_a(BaseService::ValidationFailure)
        expect(result.error.messages[:quote]).to eq(["cloning_disallowed"])

        quote.reload
        expect(quote.approved?).to eq(true)
        expect(quote.void_reason).to eq(nil)
      end
    end

    context "when license is not premium" do
      it "returns forbidden status" do
        expect(result).not_to be_success
        expect(result.error).to be_a(BaseService::ForbiddenFailure)
        expect(result.error.code).to eq("feature_unavailable")
      end
    end
  end
end
