require "test_helper"

class PricesControllerTest < ActionDispatch::IntegrationTest
  def setup
    @btc_price = Price.create!(symbol: 'BTC', price: 50000.0, last_updated_at: Time.current)
  end

  test "show returns cached price for an existing symbol" do
    get price_url(symbol: 'btc') # Test case insensitivity

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal 'BTC', json_response['symbol']
    assert_equal 50000.0, json_response['price']
  end

  test "show returns 404 for a missing symbol" do
    get price_url(symbol: 'UNKNOWN')

    assert_response :not_found
    json_response = JSON.parse(response.body)
    assert_includes json_response['error'], 'not found in cache'
  end

  test "caching behavior: it doesn't trigger a job during request" do
    # Ensure no external network requests are made during this controller call
    WebMock.disable_net_connect!

    assert_no_enqueued_jobs do
      get price_url(symbol: 'btc')
    end

    assert_response :success
  end
end
