# frozen_string_literal: true

require "rails_helper"

RSpec.describe Quotes::VoidService do
  subject(:void_service) { described_class.new(quote:, reason:) }

  let(:quote) { create(:quote) }
  let(:reason) { "manual" }

  describe ".call" do
    let(:result) { void_service.call }

    context "when license is premium", :premium do
      it "voides the quote and sets the correct reason" do
        expect(result).to be_success
        expect(result.quote.voided?).to eq(true)
        expect(result.quote.void_reason).to eq(reason)
        expect(result.quote.share_token).to eq(nil)
      end
    end

    context "when reason is invalid", :premium do
      context "when reason is blank" do
        let(:reason) { nil }

        it "returns validation failure" do
          expect(result).not_to be_success
          expect(result.error).to be_a(BaseService::ValidationFailure)
          expect(result.error.messages[:quote]).to eq(["incorrect_void_reason"])
        end
      end

      context "when reason is invalid" do
        let(:reason) { "invalid_reason" }

        it "returns validation failure" do
          expect(result).not_to be_success
          expect(result.error).to be_a(BaseService::ValidationFailure)
          expect(result.error.messages[:quote]).to eq(["incorrect_void_reason"])
        end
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
