class CreatePrompts < ActiveRecord::Migration[7.1]
  def change
    create_table :prompts do |t|
      t.references :author, null: false, foreign_key: { to_table: :users }, index: true
      t.string :title, null: false
      t.text :body, null: false
      t.string :tags, default: "", null: false
      t.integer :word_count, default: 0, null: false
      t.integer :char_count, default: 0, null: false
      t.timestamps
    end

    add_index :prompts, :created_at
  end
end
