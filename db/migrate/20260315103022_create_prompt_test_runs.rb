class CreatePromptTestRuns < ActiveRecord::Migration[7.1]
  def change
    create_table :prompt_test_runs do |t|
      t.references :prompt, null: false, foreign_key: true, index: true
      t.references :user, null: false, foreign_key: true, index: true
      t.string :status, null: false, default: "pending"
      t.string :model, default: "claude-sonnet-4-6"
      t.text :response_text
      t.text :error_message
      t.integer :duration_ms, default: 0, null: false
      t.timestamps
    end

    add_index :prompt_test_runs, [:prompt_id, :created_at]
  end
end
