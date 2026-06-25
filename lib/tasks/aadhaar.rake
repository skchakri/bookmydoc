# frozen_string_literal: true

namespace :aadhaar do
  desc "Encrypt existing plaintext aadhar_number values on patients and doctors"
  task encrypt_existing: :environment do
    unless ActiveRecord::Encryption.config.support_unencrypted_data
      abort "Set config.active_record.encryption.support_unencrypted_data = true before backfilling."
    end

    [Patient, Doctor].each do |model|
      total = model.count
      encrypted = 0

      model.find_each do |record|
        plaintext = record.aadhar_number
        next if plaintext.blank?

        # Already-encrypted rows store a ciphertext envelope, so the
        # before-type-cast value differs from the decrypted plaintext.
        # Plaintext (un-migrated) rows store the value verbatim.
        next if record.read_attribute_before_type_cast(:aadhar_number) != plaintext

        # Re-save through the model so the `encrypts` directive serializes the
        # value exactly once. Force the attribute dirty because assigning the
        # same decrypted plaintext would otherwise be a no-op and skip the write.
        record.aadhar_number_will_change!
        record.save!(validate: false)
        encrypted += 1
      end

      puts "#{model.name}: encrypted #{encrypted} of #{total} record(s)."
    end

    puts "Backfill complete. Once verified, set support_unencrypted_data = false."
  end
end
