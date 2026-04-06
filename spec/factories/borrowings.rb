# frozen_string_literal: true

FactoryBot.define do
  factory :borrowing do
    user
    book
    borrowed_at { Time.zone.now }
    due_at { borrowed_at + 2.weeks }
    returned_at { nil }

    trait :returned do
      returned_at { Time.zone.now }
    end
  end
end
