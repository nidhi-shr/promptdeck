class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
    :recoverable, :rememberable, :validatable

  has_many :prompts, foreign_key: :author_id, dependent: :destroy, inverse_of: :author
  has_many :comments, foreign_key: :author_id, dependent: :destroy, inverse_of: :author

  validates :name, presence: true, length: { maximum: 80 }

  def display_name
    name.presence || email.split("@").first
  end
end
