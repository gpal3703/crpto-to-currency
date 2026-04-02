require 'net/http'
require 'uri'
require 'json'

class CurrencyFetcherJob < ApplicationJob
  queue_as :default

  def perform
    # Use all symbols defined in the service map
    symbols = CoinGeckoService::SYMBOL_MAP.keys
    
    data = CoinGeckoService.fetch_prices(symbols)

    if data
      data.each do |cg_id, price_info|
        symbol = CoinGeckoService.symbol_for_id(cg_id)
        next unless symbol

        price_record = Price.find_or_initialize_by(symbol: symbol)
        price_record.update!(
          price: price_info['usd'],
          last_updated_at: Time.current
        )

        # Optional: Sync with Redis if needed for other parts of the app
        $redis.set("price:#{symbol}", price_record.to_json) if defined?($redis) && $redis
      end
      Rails.logger.info "Successfully updated prices for: #{symbols.join(', ')}"
    else
      # If API fails, we don't update anything, effectively serving the last known price from DB.
      Rails.logger.warn "Failed to fetch updated prices. Continuing with last known values."
    end
  end
end