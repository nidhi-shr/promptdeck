class Comment < ApplicationRecord
  belongs_to :prompt
  belongs_to :author, class_name: "User"

  validates :body, presence: true, length: { maximum: 2_000 }

  scope :chronological, -> { order(created_at: :asc) }
end
