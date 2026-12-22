require "test_helper"

class AiTestTest < ActiveSupport::TestCase
  # Stands in for the Claude client and records the request it was given.
  class FakeClient
    Block = Struct.new(:type, :text)
    Reply = Struct.new(:stop_reason, :content)
    attr_reader :request

    def initialize(text: "A red circle.", stop_reason: :end_turn, error: nil)
      @reply, @error = Reply.new(stop_reason, [ Block.new(:thinking), Block.new(:text, text) ]), error
    end

    def beta = self
    def messages = self

    def create(**request)
      @request = request
      raise @error if @error
      @reply
    end
  end

  test "sends an image and returns the reply" do
    client = FakeClient.new
    assert_equal "A red circle.", run_test(:image, png, client:)
    assert_equal "image/png", client.request[:messages][0][:content][0][:source][:media_type]
  end

  test "sends text and HTML as text" do
    client = FakeClient.new
    run_test(:text, "<!DOCTYPE html><p>Caf\u00e9</p>", client:)
    assert_equal "<!DOCTYPE html><p>Caf\u00e9</p>", client.request[:messages][0][:content][0][:source][:data]
  end

  test "sends a PDF for text tools only" do
    client = FakeClient.new
    run_test(:text, "%PDF-1.4\n", client:)
    assert_equal "application/pdf", client.request[:messages][0][:content][0][:source][:media_type]
    assert_raises(AiTest::Error) { run_test(:image, "%PDF-1.4\n") }
  end

  test "rejects bad files without calling the AI" do
    client = FakeClient.new
    [ [ :image, "just text" ], [ :image, "" ], [ :text, "\x00\xFF".b ], [ :text, "a" * 101.kilobytes ],
      [ :image, png + "0" * 5.megabytes ] ].each do |kind, data|
      assert_raises(AiTest::Error) { run_test(kind, data, client:) }
    end
    assert_raises(AiTest::Error) { AiTest.new(kind: :image, file: nil, client:).run }
    assert_nil client.request
  end

  test "explains refusals and connection failures" do
    assert_match "declined", assert_raises(AiTest::Error) { run_test(:image, png, client: FakeClient.new(stop_reason: :refusal)) }.message
    error = Anthropic::Errors::APIConnectionError.new(url: URI("https://example.com"))
    assert_equal :bad_gateway, assert_raises(AiTest::Error) { run_test(:image, png, client: FakeClient.new(error:)) }.status
  end

  private

  def png = file_fixture("circle.png").binread

  def run_test(kind, data, client: FakeClient.new)
    tempfile = Tempfile.new.tap { |f| f.binmode; f.write(data); f.flush }
    AiTest.new(kind:, client:, file: ActionDispatch::Http::UploadedFile.new(tempfile:, filename: "file")).run
  end
end
