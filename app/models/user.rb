class User < ApplicationRecord
  has_many :borrowings
  has_many :books, through: :borrowings

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  USER_TYPES = [ "Member", "Librarian" ]

  validates_inclusion_of :user_type, in: USER_TYPES
end
