require "test_helper"

class ToolsControllerTest < ActionDispatch::IntegrationTest
  test "every tool has a page and a sidebar link" do
    get root_url
    ProtectionTool.all.each { |tool| assert_select "nav a[href=?]", tool_path(tool), tool.name }

    ProtectionTool.all.each do |tool|
      get tool_url(tool)
      assert_response :success
      assert_select "h1", tool.name
      assert_select "a[aria-current=page]", tool.name
      assert_select "input[type=file]", tool.test_kind ? 1 : 0
    end
  end

  test "credits the fonts in the footer" do
    get root_url
    assert_select "footer a[href='https://www.dafont.com/super-bopstar.font']", "Super Bopstar"
    assert_select "footer a[href='https://github.com/erikdkennedy/figtree']", "Figtree"
  end

  test "shows further reading only on tools that have it" do
    get tool_url("sans-ai")
    assert_select "main a", "The anti-AI font also blocks screen readers"
    get tool_url("glaze")
    assert_select "main h2", text: "Further reading", count: 0
  end

  test "remembers a hidden sidebar" do
    cookies[:sidebar] = "hidden"
    get root_url
    assert_select "nav[hidden]"
    assert_select ".sidebar > button[aria-expanded=false]", "Show menu"
  end

  test "explains a missing or unsupported file" do
    post test_tool_url("glaze")
    assert_response :unprocessable_entity
    assert_select ".error", "Choose a file first."
  end

  test "unknown tools and tools without a test are not found" do
    get tool_url("nope")
    assert_response :not_found
    post test_tool_url("antifake")
    assert_response :not_found
  end
end
