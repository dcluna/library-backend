class Borrowing < ApplicationRecord
  belongs_to :book
  belongs_to :user

  validate :cannot_borrow_same_book_twice_at_the_same_time

  before_save :set_default_borrowed_at, unless: :borrowed_at
  before_save :set_default_due_at, unless: :due_at

  scope :active, -> () { where(returned_at: nil) }
  scope :returned, -> () { where.not(returned_at: nil) }
  scope :overdue, ->(day: Date.today) { active.where("due_at::date < ?", day) }
  scope :due_today, ->(day: Date.today) { active.where("due_at::date = ?", day) }

  def days_overdue
    return 0 unless overdue?
    ((Date.today - due_at.to_date)).to_i
  end

  def overdue?
    returned_at.nil? && due_at.to_date < Date.today
  end

  private

  def set_default_borrowed_at
    self.borrowed_at = self.created_at
  end

  def set_default_due_at
    self.due_at = self.borrowed_at + 2.weeks
  end

  def cannot_borrow_same_book_twice_at_the_same_time
    # Skip validation if missing required fields
    return unless book_id && user_id && borrowed_at

    base_scope = Borrowing.where(book_id: book_id, user_id: user_id)
                          .where.not(id: id) # Exclude self if updating

    # Define this borrowing's time range
    this_start = borrowed_at
    this_end = returned_at

    # Check for active borrowings (always conflict)
    if (!this_end && base_scope.active.exists?) ||
       (this_end && base_scope.active.where("borrowed_at < ?", returned_at).exists?)
      errors.add(:book_id, "is already borrowed and not returned")
      return
    end

    # Check for overlap with returned borrowings using PostgreSQL OVERLAPS
    # Two time ranges overlap if: start1 < end2 AND start2 < end1
    overlapping = base_scope.returned.where(
      "borrowed_at < ? AND returned_at > ?",
      this_end,
      this_start
    )

    if overlapping.exists?
      errors.add(:book_id, "has overlapping borrowing period")
    end
  end
end
