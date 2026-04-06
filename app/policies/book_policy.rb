# frozen_string_literal: true

class BookPolicy < ApplicationPolicy
  def index?
    user.present?
  end

  def show?
    user.present?
  end

  def create?
    user&.librarian?
  end

  def update?
    user&.librarian?
  end

  def destroy?
    user&.librarian?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end
end
