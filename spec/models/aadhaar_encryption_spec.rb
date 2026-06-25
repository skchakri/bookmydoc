require 'rails_helper'
require 'rake'

RSpec.describe 'Aadhaar encryption', type: :model do
  describe Patient do
    let(:plaintext) { '123456789012' }
    let!(:patient) { create(:patient_profile, aadhar_number: plaintext) }

    it 'reads back the decrypted plaintext through the model' do
      expect(patient.reload.aadhar_number).to eq(plaintext)
    end

    it 'stores ciphertext at rest, not the plaintext' do
      raw = Patient.connection.select_value(
        Patient.where(id: patient.id).select(:aadhar_number).to_sql
      )

      expect(raw).not_to eq(plaintext)
      expect(raw).to include('"p":') # encrypted message envelope
    end

    it 'still enforces uniqueness under deterministic encryption' do
      duplicate = build(:patient_profile, aadhar_number: plaintext)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:aadhar_number]).to be_present
    end

    it 'finds a record by its plaintext aadhaar (deterministic lookup)' do
      expect(Patient.find_by(aadhar_number: plaintext)).to eq(patient)
    end

    it 'keeps validating the plaintext length' do
      expect(build(:patient_profile, aadhar_number: '123')).not_to be_valid
    end
  end

  describe Doctor do
    it 'stores the doctor aadhaar as ciphertext at rest' do
      doctor_user = create(:user, :doctor)
      doctor = doctor_user.doctor_profile

      raw = Doctor.connection.select_value(
        Doctor.where(id: doctor.id).select(:aadhar_number).to_sql
      )

      expect(raw).not_to eq(doctor.aadhar_number)
      expect(raw).to include('"p":')
    end
  end

  describe 'aadhaar:encrypt_existing backfill' do
    before(:all) do
      Rake.application.rake_require('tasks/aadhaar', [Rails.root.join('lib').to_s])
      Rake::Task.define_task(:environment)
    end

    let(:task) { Rake::Task['aadhaar:encrypt_existing'] }

    after { task.reenable }

    it 'encrypts a legacy plaintext row exactly once (no double-encryption)' do
      patient = create(:patient_profile)
      # Simulate a legacy plaintext row by writing it raw, bypassing encryption.
      Patient.connection.execute(
        "UPDATE patients SET aadhar_number = '999988887777' WHERE id = #{patient.id}"
      )

      task.invoke

      patient.reload
      # The decisive check: reads back the *original* plaintext, not a nested
      # ciphertext envelope (which is what double-encryption would yield).
      expect(patient.aadhar_number).to eq('999988887777')

      raw = Patient.connection.select_value(
        "SELECT aadhar_number FROM patients WHERE id = #{patient.id}"
      )
      expect(raw).not_to eq('999988887777')
      expect(raw).to include('"p":')
    end
  end
end
