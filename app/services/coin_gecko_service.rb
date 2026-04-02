class CoinGeckoService
  include HTTParty
  base_uri 'https://api.coingecko.com/api/v3'

  API_KEY = 'CG-u5ZvsvVpyous4vka8YZcQcAr'

  # Mapping of symbols to CoinGecko IDs
  SYMBOL_MAP = {
    'BTC' => 'bitcoin',
    'ETH' => 'ethereum',
    'SOL' => 'solana',
    'USDT' => 'tether',
    'DOGE' => 'dogecoin',
    'ADA' => 'cardano',
    'DOT' => 'polkadot'
  }.freeze

  def self.fetch_prices(symbols)
    ids = symbols.map { |s| SYMBOL_MAP[s.upcase] }.compact.join(',')
    return {} if ids.empty?

    options = {
      headers: { 'x-cg-demo-api-key' => API_KEY },
      query: { ids: ids, vs_currencies: 'usd' }
    }

    response = get('/simple/price', options)

    if response.success?
      response.parsed_response
    else
      Rails.logger.error "CoinGecko API Error: #{response.code} - #{response.body}"
      nil
    end
  rescue StandardError => e
    Rails.logger.error "CoinGecko API Exception: #{e.message}"
    nil
  end

  def self.id_for_symbol(symbol)
    SYMBOL_MAP[symbol.upcase]
  end

  def self.symbol_for_id(id)
    SYMBOL_MAP.key(id.downcase)
  end
end
