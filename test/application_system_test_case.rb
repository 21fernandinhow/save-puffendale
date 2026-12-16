require "test_helper"

# Capybara 3.40 resets the browser with the CDP call
# Storage.clearDataForOrigin(origin: "*"), which recent Chrome versions reject
# ("* is not a valid URL"). Clear cookies through Network instead.
module ChromeResetCompat
  private

  def execute_cdp(cmd, params = {})
    return super("Network.clearBrowserCookies") if cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetCompat)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end
