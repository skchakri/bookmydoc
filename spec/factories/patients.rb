FactoryBot.define do
  factory :patient_profile, class: 'Patient' do
    association :user, factory: [:user, :patient]
    aadhar_number { generate(:aadhar_number) }
  end
end
