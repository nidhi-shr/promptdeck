class PromptTestRunsController < ApplicationController
  def create
    @prompt = Prompt.find(params[:prompt_id])
    @run = @prompt.test_runs.create!(user: current_user, status: "pending")

    RunPromptTestJob.perform_later(@run.id)

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @prompt }
    end
  end
end
