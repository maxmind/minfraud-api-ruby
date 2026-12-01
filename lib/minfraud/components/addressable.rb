# frozen_string_literal: true

module Minfraud
  module Components
    # This is a parent class for the Billing and Shipping components.
    class Addressable < Base
      include Minfraud::Validates
      include ::Minfraud::Enum

      # The first name of the end user as provided in their billing / shipping
      # information.
      #
      # @return [String, nil]
      attr_accessor :first_name

      # The last name of the end user as provided in their billing / shipping
      # information.
      #
      # @return [String, nil]
      attr_accessor :last_name

      # The company of the end user as provided in their billing / shipping
      # information.
      #
      # @return [String, nil]
      attr_accessor :company

      # The first line of the user's billing / shipping address.
      #
      # @return [String, nil]
      attr_accessor :address

      # The second line of the user's billing / shipping address.
      #
      # @return [String, nil]
      attr_accessor :address_2

      # The city of the user's billing / shipping address.
      #
      # @return [String, nil]
      attr_accessor :city

      # The ISO 3166-2 subdivision code for the user's billing / shipping
      # address.
      #
      # @see https://en.wikipedia.org/wiki/ISO_3166-2
      #
      # @return [String, nil]
      attr_accessor :region

      # The two character ISO 3166-1 alpha-2 country code of the user's billing
      # / shipping address.
      #
      # @see https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2
      #
      # @return [String, nil]
      attr_accessor :country

      # The postal code of the user's billing / shipping address.
      #
      # @return [String, nil]
      attr_accessor :postal

      # The phone number without the country code for the user's billing /
      # shipping address. Punctuation characters will be stripped. After
      # stripping punctuation characters, the number must contain only digits.
      #
      # @return [String, nil]
      attr_accessor :phone_number

      # The country code for the phone number associated with the user's
      # billing / shipping address. If you provide this information then you
      # must provide at least one digit.
      #
      # @return [String, nil]
      attr_accessor :phone_country_code

      # The method used for the most recent completed verification of the
      # phone number. If the phone number is not verified, you can set the
      # method of the most recent attempt if your system records it. Do not
      # set this if you did not try to verify the phone number. This must be
      # one of +:delivered_code+, +:network+, or +:other+.
      # +:delivered_code+ is a code delivered to the phone, such as by SMS,
      # voice call, or messaging app. +:network+ is verification through the
      # mobile network operator, such as silent network authentication.
      #
      # @!attribute phone_verification_method
      #
      # @return [Symbol, nil]
      enum_accessor :phone_verification_method, %i[delivered_code network other]

      # Whether the end user has verified that they control the phone number,
      # as of the time of the event. Set this to +true+ if your system
      # considers the phone number verified as of the time of the event. An
      # earlier completed verification still counts, even if a newer attempt
      # is pending or failed. Set it to +false+ if the phone number is not
      # verified. This includes one whose only verification is pending or
      # failed, and one that you did not try to verify. Leaving this unset is
      # not equivalent to +false+. If your system does not track phone
      # verification, leave this unset.
      #
      # @return [Boolean, nil]
      attr_accessor :phone_was_verification_successful

      # The date and time that the end user completed the most recent
      # verification of the phone number, if known. Set this only if
      # +phone_was_verification_successful+ is +true+. The string must be in
      # the RFC 3339 date-time format, e.g., "2012-04-12T23:20:50.52Z". The
      # time must not be before 1970-01-01T00:00:00Z or more than two days in
      # the future. The web service ignores a time outside this range and
      # returns a warning.
      #
      # @see https://datatracker.ietf.org/doc/html/rfc3339
      #
      # @return [String, nil]
      attr_accessor :phone_verification_time

      # @param params [Hash] Hash of parameters. Each key/value should
      #   correspond to one of the available attributes.
      def initialize(params = {})
        @first_name                        = params[:first_name]
        @last_name                         = params[:last_name]
        @company                           = params[:company]
        @address                           = params[:address]
        @address_2                         = params[:address_2]
        @city                              = params[:city]
        @region                            = params[:region]
        @country                           = params[:country]
        @postal                            = params[:postal]
        @phone_number                      = params[:phone_number]
        @phone_country_code                = params[:phone_country_code]
        self.phone_verification_method     = params[:phone_verification_method]
        @phone_was_verification_successful = params[:phone_was_verification_successful]
        @phone_verification_time           = params[:phone_verification_time]

        validate
      end

      private

      def validate
        return if !Minfraud.enable_validation

        validate_string('first_name', 255, @first_name)
        validate_string('last_name', 255, @last_name)
        validate_string('company', 255, @company)
        validate_string('address', 255, @address)
        validate_string('address_2', 255, @address_2)
        validate_string('city', 255, @city)
        validate_subdivision_code('region', @region)
        validate_country_code('country', @country)
        validate_string('postal', 255, @postal)
        validate_string('phone_number', 255, @phone_number)
        validate_telephone_country_code('phone_country_code', @phone_country_code)
        validate_boolean('phone_was_verification_successful', @phone_was_verification_successful)
        validate_rfc3339('phone_verification_time', @phone_verification_time)
      end
    end
  end
end
