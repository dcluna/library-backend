class Book < ApplicationRecord
  has_many :borrowings, dependent: :destroy
  has_many :users, through: :borrowings

  SEARCHABLE_ATTRIBUTES = [
    "title",
    "author",
    "genre"
  ]
  validates_numericality_of :total_copies, only_integer: true, greater_than_or_equal_to: 0

  with_options allow_nil: true do |assoc|
    assoc.validates_presence_of :title
    assoc.validates_presence_of :author
    assoc.validates_presence_of :genre
    assoc.validates_presence_of :isbn
  end

  def as_json(options = {})
    super(options).merge("available_copies" => available_copies)
  end

  # Check if book is available for borrowing
  def available?
    return false if total_copies.nil? || total_copies <= 0

    borrowed_count = borrowings.active.count
    borrowed_count < total_copies
  end

  # Get number of available copies
  def available_copies
    return 0 if total_copies.nil? || total_copies <= 0

    borrowed_count = borrowings.active.count
    total_copies - borrowed_count
  end
end
