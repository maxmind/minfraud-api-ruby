# frozen_string_literal: true

require 'minfraud/model/address'

module Minfraud
  module Model
    # Model containing information about the shipping address.
    class ShippingAddress < Address
      # The distance in kilometers from the shipping address to the billing
      # address.
      #
      # @return [Integer, nil]
      attr_reader :distance_to_billing_address

      # This is true if the shipping address is associated with fraudulent
      # transactions. The minFraud web service deprecated this field. This is
      # nil when the web service does not return it.
      #
      # @return [Boolean, nil]
      # @deprecated This attribute will be removed in v3.0.0.
      attr_reader :is_high_risk

      # @!visibility private
      def initialize(record)
        super

        @distance_to_billing_address = get('distance_to_billing_address')
        @is_high_risk                = get('is_high_risk')
      end
    end
  end
end
