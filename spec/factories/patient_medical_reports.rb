FactoryBot.define do
  factory :patient_medical_report do
    association :patient, factory: [:user, :patient]
    report_type { 'Blood Test' }
    report_date { Date.current }
    uploaded_by { 'Self' }

    after(:build) do |report|
      report.report_file.attach(
        io: File.open(Rails.root.join('spec/fixtures/files/sample.pdf')),
        filename: 'sample.pdf',
        content_type: 'application/pdf'
      )
    end
  end
end
