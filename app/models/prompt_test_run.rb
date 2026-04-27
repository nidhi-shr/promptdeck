class PromptTestRun < ApplicationRecord
  STATUSES = %w[pending running completed failed].freeze

  belongs_to :prompt
  belongs_to :user

  validates :status, inclusion: { in: STATUSES }

  scope :recent, -> { order(created_at: :desc) }

  def in_progress?
    %w[pending running].include?(status)
  end

  def succeeded?
    status == "completed"
  end

  def failed?
    status == "failed"
  end
end
