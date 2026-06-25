FactoryBot.define do
  sequence(:aadhar_number) { |n| format('%012d', n) }
  sequence(:medical_license_number) { |n| "MCI-#{100_000 + n}" }

  factory :user do
    sequence(:full_name) { |n| "Test User #{n}" }
    sequence(:phone_number) { |n| format('98%08d', n) }
    password { 'password123' }
    role { :patient }

    trait :patient do
      role { :patient }
    end

    trait :doctor do
      role { :doctor }
      is_verified { true }

      after(:build) do |user|
        user.build_doctor_profile(
          specialization: 'General Medicine',
          aadhar_number: generate(:aadhar_number),
          medical_license_number: generate(:medical_license_number),
          consultation_fee_initial: 200,
          consultation_fee_due: 300
        )
      end
    end

    trait :admin do
      role { :admin }
    end

    trait :lab do
      role { :lab }
    end
  end
end
