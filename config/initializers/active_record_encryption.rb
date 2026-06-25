# frozen_string_literal: true

# Active Record Encryption keys.
#
# Sensitive PII (e.g. patients/doctors aadhar_number) is encrypted at rest via
# `encrypts ... deterministic: true`. Keys are sourced, in order of preference:
#   1. ENV vars (matches this project's ENV-driven, no-master-key convention)
#   2. Rails encrypted credentials (active_record_encryption.*) when present
#   3. A non-production fallback so dev/test boot without external secrets
#
# Generate a fresh production key set with: `bin/rails db:encryption:init`
# and set the three ENV vars below in the production environment.
#
# We populate `config.active_record.encryption.*` here. Rails' encryption
# railtie reads these values via `**config.active_record.encryption` in a
# `config.after_initialize` hook (Rails 7.1), so setting them in this
# initializer makes them win over the (empty) credentials lookup.
module BookMyDocEncryptionKeys
  module_function

  def credentials
    Rails.application.credentials.active_record_encryption
  end

  def primary_key
    ENV["AR_ENCRYPTION_PRIMARY_KEY"].presence || credentials&.primary_key || dev_fallback(:primary_key)
  end

  def deterministic_key
    ENV["AR_ENCRYPTION_DETERMINISTIC_KEY"].presence || credentials&.deterministic_key || dev_fallback(:deterministic_key)
  end

  def key_derivation_salt
    ENV["AR_ENCRYPTION_KEY_DERIVATION_SALT"].presence || credentials&.key_derivation_salt || dev_fallback(:key_derivation_salt)
  end

  # Dev/test only. NEVER relied upon in production — see guard below.
  DEV_KEYS = {
    primary_key: "0MyY0bWwK5p5eh0Md7QvLZYjktzDGwbI",
    deterministic_key: "RfTbfaokfyCt2Blm0JRWRozZiIbqUxkp",
    key_derivation_salt: "wK8n3utaPM7il1qiYacLDCobSjHbRDgF"
  }.freeze

  def dev_fallback(name)
    return nil if Rails.env.production?

    DEV_KEYS.fetch(name)
  end
end

primary_key = BookMyDocEncryptionKeys.primary_key
deterministic_key = BookMyDocEncryptionKeys.deterministic_key
key_derivation_salt = BookMyDocEncryptionKeys.key_derivation_salt

if Rails.env.production? && (primary_key.blank? || deterministic_key.blank? || key_derivation_salt.blank?)
  raise "Active Record Encryption keys missing. Set AR_ENCRYPTION_PRIMARY_KEY, " \
        "AR_ENCRYPTION_DETERMINISTIC_KEY and AR_ENCRYPTION_KEY_DERIVATION_SALT."
end

if primary_key.present?
  Rails.application.config.active_record.encryption.primary_key = primary_key
  Rails.application.config.active_record.encryption.deterministic_key = deterministic_key
  Rails.application.config.active_record.encryption.key_derivation_salt = key_derivation_salt
  # Allow reading legacy plaintext rows during the encryption rollout. Run
  # `bin/rails aadhaar:encrypt_existing` to backfill, then set this to false.
  Rails.application.config.active_record.encryption.support_unencrypted_data = true
end
