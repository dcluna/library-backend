class CreateBorrowings < ActiveRecord::Migration[8.0]
  def change
    create_table :borrowings do |t|
      t.references :book, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :borrowed_at, null: false
      t.datetime :due_at, null: false
      t.datetime :returned_at

      t.timestamps
    end

    add_index :borrowings, :borrowed_at
    add_index :borrowings, :due_at
    add_index :borrowings, :returned_at
    add_index :borrowings, [ :book_id, :user_id ], unique: true, where: 'returned_at IS NULL'
  end
end
