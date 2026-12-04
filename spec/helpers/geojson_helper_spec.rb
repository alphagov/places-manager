require "rails_helper"

RSpec.describe GeojsonHelper do
  describe "#geojson_dataurl" do
    let(:place) { instance_double("place", lng: -0.1236, lat: 51.5316) }

    it "returns a valid data URL" do
      uri = URI.parse(geojson_dataurl(place))

      expect(uri.scheme).to eq("data")
      expect(uri.opaque).to start_with("application/geo+json;base64,")
    end
  end
end
