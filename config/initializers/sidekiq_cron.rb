# sidekiq-cron configuration
Sidekiq.configure_server do |config|
  config.on(:startup) do
    Sidekiq::Cron::Job.create(
      name: 'Fetch Currency Prices every minute',
      cron: '*/1 * * * *',
      class: 'CurrencyFetcherJob'
    )
  end
end
