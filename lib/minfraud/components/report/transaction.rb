# frozen_string_literal: true

module Minfraud
  module Components
    # Components for the Report Transaction API.
    module Report
      # Contains the fields used in the Report Transaction API.
      #
      # @see https://dev.maxmind.com/minfraud/report-a-transaction/?lang=en
      class Transaction < Base
        include ::Minfraud::Enum
        include ::Minfraud::Validates

        # The IP address of the customer placing the order. This should be
        # passed as a string like "152.216.7.110".
        #
        # @return [String, nil]
        # @deprecated An IP address is a poor way to identify a transaction.
        #   Use {#transaction_id}, {#minfraud_id}, or {#maxmind_id} instead.
        #   This attribute will be removed in v3.0.0.
        attr_accessor :ip_address

        # A symbol indicating the likelihood that a transaction may be
        # fraudulent.
        #
        # This may be one of +:chargeback+, +:clear+ (to retract a previous
        # report), +:not_fraud+, +:spam_or_abuse+, or +:suspected_fraud+.
        #
        # @!attribute tag
        #
        # @return [Symbol, nil]
        enum_accessor :tag, %i[chargeback clear not_fraud spam_or_abuse suspected_fraud]

        # A string which is provided by your payment processor indicating the
        # reason for the chargeback.
        #
        # @return [String, nil]
        attr_accessor :chargeback_code

        # A unique eight character string identifying a minFraud Standard or
        # Premium request. These IDs are returned in the maxmindID field of a
        # response for a successful minFraud request. This field is not required
        # if you provide at least one of the transaction's minfraud_id or
        # transaction_id. You are encouraged to provide it, if possible.
        #
        # @return [String, nil]
        attr_accessor :maxmind_id

        # A UUID that identifies a minFraud Score, minFraud Insights, or
        # minFraud Factors request. This ID is returned at /id in the response.
        # This field is not required if you provide at least one of the
        # transaction's maxmind_id or transaction_id. You are encouraged to
        # provide it, if possible.
        #
        # @return [String, nil]
        attr_accessor :minfraud_id

        # Your notes on the fraud tag associated with the transaction. We
        # manually review many reported transactions to improve our scoring for
        # you so any additional details to help us understand context are
        # helpful.
        #
        # @return [String, nil]
        attr_accessor :notes

        # The transaction ID you originally passed to minFraud. This field
        # is not required if you provide at least one of the transaction's
        # maxmind_id or minfraud_id. You are encouraged to provide it, if
        # possible.
        #
        # @return [String, nil]
        attr_accessor :transaction_id

        # @param params [Hash] Hash of parameters. Each key/value should
        #   correspond to one of the available attributes. The +:ip_address+
        #   key is deprecated. Use +:transaction_id+, +:minfraud_id+, or
        #   +:maxmind_id+ instead. This key will be removed in v3.0.0.
        def initialize(params = {})
          @ip_address      = params[:ip_address]
          @chargeback_code = params[:chargeback_code]
          @maxmind_id      = params[:maxmind_id]
          @minfraud_id     = params[:minfraud_id]
          @notes           = params[:notes]
          @transaction_id  = params[:transaction_id]
          self.tag         = params[:tag]

          validate
        end

        private

        def validate
          return if !Minfraud.enable_validation

          validate_ip('ip_address', @ip_address)
          validate_not_boolean('maxmind_id', @maxmind_id)
          if !@maxmind_id.to_s.empty? && @maxmind_id.to_s.length != 8
            raise InvalidInputError, 'The maxmind_id value is not valid. It must be 8 characters long.'
          end

          validate_uuid('minfraud_id', @minfraud_id)
          validate_not_boolean('chargeback_code', @chargeback_code)
          validate_not_boolean('notes', @notes)
          validate_not_boolean('transaction_id', @transaction_id)

          raise ArgumentError, 'The tag is required.' if tag.nil?

          if ip_address.nil? &&
             (minfraud_id.nil? || empty_uuid?(minfraud_id)) &&
             (maxmind_id.nil? || maxmind_id.to_s.empty?) &&
             (transaction_id.nil? || transaction_id.to_s.empty?)
            raise ArgumentError, 'At least one of the following is required: minfraud_id, maxmind_id, transaction_id.'
          end
        end

        def empty_uuid?(value)
          stripped_value = value.to_s.delete('-')
          stripped_value == '0' * 32
        end
      end
    end
  end
end
