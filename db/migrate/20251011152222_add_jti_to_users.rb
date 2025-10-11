class AddJtiToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :jti, :string
    add_index :users, :jti, unique: true, where: 'jti IS NOT NULL'
  end
end
