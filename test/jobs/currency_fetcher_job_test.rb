require "test_helper"

class CurrencyFetcherJobTest < ActiveJob::TestCase
  def setup
    Price.delete_all
    @symbols = CoinGeckoService::SYMBOL_MAP.keys
    
    # Create an initial record for BTC
    @btc_price = Price.create!(symbol: 'BTC', price: 50000.0, last_updated_at: 1.hour.ago)
  end

  test "successfully fetches and updates prices" do
    # Stub successful response for BTC and ETH
    stub_request(:get, /api.coingecko.com\/api\/v3\/simple\/price/)
      .to_return(status: 200, body: { 
        "bitcoin" => { "usd" => 60000.0 },
        "ethereum" => { "usd" => 3000.0 }
      }.to_json, headers: { 'Content-Type' => 'application/json' })

    # BTC exists (1), ETH is new (+1). Total should become 2.
    assert_difference 'Price.count', 1 do
      CurrencyFetcherJob.perform_now
    end

    @btc_price.reload
    assert_equal 60000.0, @btc_price.price.to_f
    assert_in_delta Time.current, @btc_price.last_updated_at, 1.second

    eth_price = Price.find_by(symbol: 'ETH')
    assert_not_nil eth_price
    assert_equal 3000.0, eth_price.price.to_f
  end

  test "fallback logic: serves last known price if API fails" do
    # Record initial values
    initial_price = @btc_price.price
    initial_updated_at = @btc_price.last_updated_at

    # Stub failure response
    stub_request(:get, /api.coingecko.com\/api\/v3\/simple\/price/)
      .to_return(status: 500, body: "Internal Server Error")

    CurrencyFetcherJob.perform_now

    # Check that the price hasn't changed
    @btc_price.reload
    assert_equal initial_price, @btc_price.price
    assert_equal initial_updated_at.to_i, @btc_price.last_updated_at.to_i
  end
end
