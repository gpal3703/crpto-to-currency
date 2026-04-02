# Monkeypatch for Sidekiq 6.x compatibility with Rails 7.1+
# Rails 7.1 removed ActiveSupport::Logger.broadcast
if Rails.gem_version >= Gem::Version.new('7.1')
  require 'active_support/logger'
  class ActiveSupport::Logger
    def self.broadcast(logger)
      Module.new do
        define_method(:add) do |*args, &block|
          super(*args, &block)
          logger.add(*args, &block)
        end

        define_method(:<<) do |x|
          super(x)
          logger << x
        end
      end
    end
  end
end

Sidekiq.configure_server do |config|
  config.redis = { url: ENV['REDIS_URL'] || 'redis://localhost:6379/0' }
end

Sidekiq.configure_client do |config|
  config.redis = { url: ENV['REDIS_URL'] || 'redis://localhost:6379/0' }
end
