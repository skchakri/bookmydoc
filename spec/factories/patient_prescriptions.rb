FactoryBot.define do
  factory :patient_prescription do
    association :patient, factory: [:user, :patient]
    prescribed_by { 'Dr. Test' }
    prescribed_date { Date.current }

    after(:build) do |prescription|
      prescription.prescription_file.attach(
        io: File.open(Rails.root.join('spec/fixtures/files/sample.pdf')),
        filename: 'sample.pdf',
        content_type: 'application/pdf'
      )
    end
  end
end
