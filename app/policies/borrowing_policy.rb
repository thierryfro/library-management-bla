# frozen_string_literal: true

class BorrowingPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    return false unless user

    user.librarian? || record.user_id == user.id
  end

  def create?
    user&.member?
  end

  def update?
    user&.librarian?
  end

  def destroy?
    false
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.librarian?
        scope.all
      else
        scope.where(user_id: user.id)
      end
    end
  end
end
