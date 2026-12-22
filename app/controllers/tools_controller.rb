class ToolsController < ApplicationController
  # Every test costs money, so limit how many one visitor can run.
  rate_limit to: 10, within: 10.minutes, only: :test, with: :too_many_tests

  before_action :set_tool, only: %i[show test]

  def index
    @tool = ProtectionTool.all.first
    render :show
  end

  def show
  end

  def test
    raise ActiveRecord::RecordNotFound unless @tool.test_kind

    @response_text = AiTest.new(kind: @tool.test_kind, file: params[:file]).run
    @filename = params[:file].original_filename
    render :show
  rescue AiTest::Error => e
    @error = e.message
    render :show, status: e.status
  end

  private

  def set_tool
    @tool = ProtectionTool.find(params[:id])
  end

  def too_many_tests
    set_tool
    @error = "You've run a lot of tests. Please wait a few minutes and try again."
    render :show, status: :too_many_requests
  end
end
