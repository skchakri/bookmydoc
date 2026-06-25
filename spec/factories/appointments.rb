FactoryBot.define do
  factory :appointment do
    association :doctor, factory: [:user, :doctor]
    association :patient, factory: [:user, :patient]
    scheduled_start { Time.current.beginning_of_day + 10.hours }
    scheduled_end { scheduled_start + 15.minutes }
    status { :confirmed }
    payment_status { :partial_paid }
    initial_fee_amount { 200 }
    remaining_fee_amount { 300 }
  end
end
