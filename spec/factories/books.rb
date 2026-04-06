# frozen_string_literal: true

FactoryBot.define do
  factory :book do
    title { Faker::Book.title }
    author { Faker::Book.author }
    genre { Faker::Book.genre }
    sequence(:isbn) { |n| "978000000#{n.to_s.rjust(4, '0')}" }
    total_copies { 2 }
  end
end
