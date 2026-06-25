FactoryBot.define do
  factory :test_result_upload do
    association :uploaded_by_patient, factory: [:user, :patient]

    after(:build) do |upload|
      upload.file.attach(
        io: File.open(Rails.root.join('spec/fixtures/files/sample.pdf')),
        filename: 'sample.pdf',
        content_type: 'application/pdf'
      )
    end
  end
end
