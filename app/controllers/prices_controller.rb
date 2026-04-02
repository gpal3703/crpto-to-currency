class PricesController < ApplicationController
  def index
    @prices = Price.all

    if @prices.empty?
      render json: { error: 'No prices found' }, status: :not_found 
    else
      render json: @prices
    end
  end

  def show
    # Find by symbol (normalized to uppercase as per model callback)
    symbol = params[:symbol].to_s.upcase
    @price = Price.find_by(symbol: symbol)

    if @price
      render json: {
        symbol: @price.symbol,
        price: @price.price.to_f,
        last_updated_at: @price.last_updated_at
      }
    else
      render json: { error: "Price for symbol '#{symbol}' not found in cache" }, status: :not_found
    end
  end

  def create
    @price = Price.new(price_params)
    if @price.save
      render json: @price, status: :created
    else
      render json: @price.errors, status: :unprocessable_entity
    end
  end

  private

  def price_params
    params.require(:price).permit(:symbol, :price, :last_updated_at)
  end
end
