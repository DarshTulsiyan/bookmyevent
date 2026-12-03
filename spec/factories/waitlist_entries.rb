FactoryBot.define do
  factory :waitlist_entry do
    association :user
    association :event
    association :ticket_tier

    status { :waiting }

    trait :notified do
      status { :notified }
      association :booking
    end

    trait :converted do
      status { :converted }
    end

    trait :abandoned do
      status { :abandoned }
    end
  end
end
