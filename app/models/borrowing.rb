class Borrowing < ApplicationRecord
  belongs_to :book
  belongs_to :user

  validates_uniqueness_of :book_id, scope: :user_id, conditions: ->() { where(returned_at: nil) }

  before_save :set_default_borrowed_at, unless: :borrowed_at
  before_save :set_default_due_at, unless: :due_at

  private

  def set_default_borrowed_at
    self.borrowed_at = self.created_at
  end

  def set_default_due_at
    self.due_at = self.borrowed_at + 2.weeks
  end
end
