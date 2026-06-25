require 'base64'
require 'json'
require 'net/http'
require 'digest'
require 'securerandom'
require 'uri'

class PaymentService
  PHONEPE_BASE_URL = ENV.fetch('PHONEPE_BASE_URL', 'https://api-preprod.phonepe.com/apis/pg-sandbox').freeze
  PHONEPE_MERCHANT_ID = ENV['PHONEPE_MERCHANT_ID']
  PHONEPE_SALT_KEY = ENV['PHONEPE_SALT_KEY']
  PHONEPE_SALT_INDEX = ENV.fetch('PHONEPE_SALT_INDEX', '1')

  class << self
    def initiate_phonepe_payment(appointment:, amount_paise:, purpose:, success_redirect_url:, callback_url:)
      ensure_phonepe_credentials!
      raise ArgumentError, 'appointment required' unless appointment
      raise ArgumentError, 'amount must be positive integer (in paise)' unless amount_paise.to_i.positive?

      merchant_transaction_id = generate_transaction_id(prefix: purpose, appointment: appointment)

      payload = {
        merchantId: PHONEPE_MERCHANT_ID,
        merchantTransactionId: merchant_transaction_id,
        merchantUserId: "patient-#{appointment.patient_id}",
        amount: amount_paise.to_i,
        redirectUrl: success_redirect_url,
        redirectMode: "REDIRECT",
        callbackUrl: callback_url,
        mobileNumber: appointment.patient&.phone_number,
        paymentInstrument: {
          type: "PAY_PAGE"
        },
        deviceContext: {
          deviceId: "appointment-#{appointment.id}"
        },
        metadata: {
          appointment_id: appointment.id,
          purpose: purpose
        }
      }

      response = phonepe_post('/pg/v1/pay', payload)
      redirect_url = response.dig('data', 'instrumentResponse', 'redirectInfo', 'url')

      {
        success: response['success'] && redirect_url.present?,
        merchant_transaction_id: merchant_transaction_id,
        redirect_url: redirect_url,
        code: response['code'],
        raw: response
      }
    rescue StandardError => e
      Rails.logger.error("PhonePe initiate payment failed: #{e.message}")
      { success: false, error: e.message }
    end

    def phonepe_payment_status(merchant_transaction_id)
      ensure_phonepe_credentials!
      path = "/pg/v1/status/#{PHONEPE_MERCHANT_ID}/#{merchant_transaction_id}"
      response = phonepe_get(path, checksum_path: path)

      {
        success: response['success'],
        state: response.dig('data', 'state'),
        transaction_id: response.dig('data', 'transactionId'),
        amount: response.dig('data', 'amount'),
        code: response['code'],
        raw: response
      }
    rescue StandardError => e
      Rails.logger.error("PhonePe status call failed: #{e.message}")
      { success: false, error: e.message }
    end

    def initiate_phonepe_refund(appointment:, amount_paise:)
      ensure_phonepe_credentials!
      raise ArgumentError, 'appointment required' unless appointment
      raise ArgumentError, 'amount must be positive integer (in paise)' unless amount_paise.to_i.positive?
      raise ArgumentError, 'missing original transaction id' if appointment.initial_payment_reference.blank?

      merchant_transaction_id = generate_transaction_id(prefix: 'REF', appointment: appointment)

      payload = {
        merchantId: PHONEPE_MERCHANT_ID,
        merchantTransactionId: merchant_transaction_id,
        originalTransactionId: appointment.initial_payment_reference,
        merchantUserId: "patient-#{appointment.patient_id}",
        amount: amount_paise.to_i
      }

      response = phonepe_post('/pg/v1/refund', payload)

      {
        success: response['success'],
        merchant_transaction_id: merchant_transaction_id,
        code: response['code'],
        raw: response
      }
    rescue StandardError => e
      Rails.logger.error("PhonePe refund failed: #{e.message}")
      { success: false, error: e.message }
    end

    private

    def phonepe_post(path, payload)
      encoded_payload = Base64.strict_encode64(payload.to_json)
      checksum = checksum(encoded_payload + path)

      uri = URI.parse("#{PHONEPE_BASE_URL}#{path}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == 'https'

      request = Net::HTTP::Post.new(uri.request_uri, request_headers(checksum))
      request['Content-Type'] = 'application/json'
      request.body = { request: encoded_payload }.to_json

      response = http.request(request)
      JSON.parse(response.body)
    end

    def phonepe_get(path, checksum_path:)
      checksum = checksum(checksum_path)
      uri = URI.parse("#{PHONEPE_BASE_URL}#{path}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == 'https'

      request = Net::HTTP::Get.new(uri.request_uri, request_headers(checksum))
      response = http.request(request)
      JSON.parse(response.body)
    end

    def request_headers(checksum)
      {
        'X-VERIFY' => checksum,
        'X-MERCHANT-ID' => PHONEPE_MERCHANT_ID
      }
    end

    def checksum(content)
      digest = Digest::SHA256.hexdigest("#{content}#{PHONEPE_SALT_KEY}")
      "#{digest}###" + PHONEPE_SALT_INDEX
    end

    def ensure_phonepe_credentials!
      missing = []
      missing << 'PHONEPE_MERCHANT_ID' if PHONEPE_MERCHANT_ID.blank?
      missing << 'PHONEPE_SALT_KEY' if PHONEPE_SALT_KEY.blank?
      raise "Missing environment variables: #{missing.join(', ')}" if missing.any?
    end

    def generate_transaction_id(prefix:, appointment:)
      "#{prefix}-APT#{appointment.id}-#{SecureRandom.hex(4)}".upcase
    end
  end
end
