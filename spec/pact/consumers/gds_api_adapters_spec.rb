ENV["PACT_DO_NOT_TRACK"] = "true"

require_relative "../../rails_helper"

require "pact/rspec"
require "factory_bot_rails"
require "rspec/mocks"
require "webmock/rspec"
require "database_cleaner-active_record"
require "plek"
require "gds_api/test_helpers/local_links_manager"
require "gds_api/test_helpers/locations_api"

# require ::File.expand_path("../../config/environment", __dir__)

Pact::Provider::ProviderStateConfiguration.include(
  WebMock::API,
  WebMock::Matchers,
  FactoryBot::Syntax::Methods,
  GdsApi::TestHelpers::LocalLinksManager,
  GdsApi::TestHelpers::LocationsApi,
  RSpec::Mocks::ExampleMethods,
)

DatabaseCleaner.allow_remote_database_url = true
DatabaseCleaner[:active_record].strategy = [:truncation, { except: %w[spatial_ref_sys] }]

RSpec.describe "Verify pacts from GDS API Adapters", :pact_v2 do
  include FactoryBot::Syntax::Methods

  http_pact_provider "Places Manager API", opts: {
    http_port: 9292,
    pact_uri: ENV["PACT_URI"],
    broker_url: ENV.fetch(
      "PACT_BROKER_BASE_URL",
      "https://govuk-pact-broker-6991351eca05.herokuapp.com",
    ),
    consumer_name: "GDS API Adapters",
    consumer_version_selectors: [
      {
        branch: ENV.fetch("PACT_CONSUMER_VERSION", "branch-main").delete_prefix("branch-"),
      },
    ],
    log_level: :warn,
    logger: Rails.logger,
    fail_if_no_pacts_found: true,
  }

  before_state_setup do
    DatabaseCleaner.clean
    GDS::SSO.test_user = FactoryBot.create(:user, permissions: %w[signin])
  end

  provider_state "a service exists called number-plate-supplier with places" do
    set_up do
      service = create(:service, slug: "number-plate-supplier")

      create(
        :place,
        service_slug: service.slug,
        latitude: 50.742754933617285,
        longitude: -1.9552618901330387,
      )
    end
  end

  provider_state "a service exists called register office exists with places, and CH25 9BJ is a split postcode" do
    set_up do
      create(:service, slug: "register-office", location_match_type: "local_authority")

      stub_locations_api_has_location("CH25 9BJ", [
        { "address" => "House 1", "latitude" => 50, "longitude" => -1, "local_custodian_code" => 1 },
        { "address" => "House 2", "latitude" => 50, "longitude" => -1, "local_custodian_code" => 2 },
        { "address" => "House 3", "latitude" => 50, "longitude" => -1, "local_custodian_code" => 3 },
      ])

      stub_local_links_manager_has_a_local_authority("achester", local_custodian_code: 1)
      stub_local_links_manager_has_a_local_authority("beechester", local_custodian_code: 2)
      stub_local_links_manager_has_a_local_authority("ceechester", local_custodian_code: 3)
    end
  end
end
