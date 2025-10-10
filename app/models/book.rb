class Book < ApplicationRecord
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
end
