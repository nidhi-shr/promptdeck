class RunPromptTestJob < ApplicationJob
  queue_as :default

  def perform(test_run_id)
    run = PromptTestRun.find_by(id: test_run_id)
    return if run.nil?

    run.update!(status: "running")
    broadcast(run)

    result = Claude::TestPrompt.new(prompt: run.prompt).call

    if result.success?
      run.update!(
        status: "completed",
        response_text: result.response_text,
        duration_ms: result.duration_ms
      )
    else
      run.update!(
        status: "failed",
        error_message: result.error_message,
        duration_ms: result.duration_ms
      )
    end

    broadcast(run)
  end

  private

  def broadcast(run)
    Turbo::StreamsChannel.broadcast_replace_to(
      "prompt_#{run.prompt_id}_test_runs",
      target: ActionView::RecordIdentifier.dom_id(run),
      partial: "prompt_test_runs/run",
      locals: {run: run}
    )
  end
end
