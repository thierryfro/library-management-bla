class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :validatable

  enum :role, { librarian: 0, member: 1 }, validate: true

  has_many :borrowings, dependent: :destroy
end
