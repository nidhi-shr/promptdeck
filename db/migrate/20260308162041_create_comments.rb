class CreateComments < ActiveRecord::Migration[7.1]
  def change
    create_table :comments do |t|
      t.references :prompt, null: false, foreign_key: true, index: true
      t.references :author, null: false, foreign_key: { to_table: :users }, index: true
      t.text :body, null: false
      t.timestamps
    end

    add_index :comments, [:prompt_id, :created_at]
  end
end
