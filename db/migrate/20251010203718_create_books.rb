class CreateBooks < ActiveRecord::Migration[8.0]
  def change
    create_table :books do |t|
      t.text :title
      t.text :author
      t.text :genre
      t.string :isbn, limit: 17
      t.bigint :total_copies

      t.timestamps
    end
  end
end
