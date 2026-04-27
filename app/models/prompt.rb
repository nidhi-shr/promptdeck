class Prompt < ApplicationRecord
  include PgSearch::Model

  belongs_to :author, class_name: "User"
  has_many :comments, dependent: :destroy
  has_many :test_runs, class_name: "PromptTestRun", dependent: :destroy

  validates :title, presence: true, length: { maximum: 200 }
  validates :body, presence: true, length: { maximum: 10_000 }

  scope :recent, -> { order(created_at: :desc) }

  pg_search_scope :search_text,
    against: {title: "A", body: "B"},
    using: {tsearch: {prefix: true, dictionary: "english"}}

  after_commit :enqueue_indexer, on: [:create, :update]

  def tag_list
    (tags || "").split(",").map(&:strip).reject(&:empty?)
  end

  def tag_list=(value)
    self.tags = Array(value).join(",") if value.is_a?(Array)
    self.tags = value if value.is_a?(String)
  end

  private

  def enqueue_indexer
    PromptIndexerJob.perform_later(id)
  end
end
