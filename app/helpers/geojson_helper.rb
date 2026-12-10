module GeojsonHelper
  def geojson_dataurl(place)
    dataurl = "data:application/geo+json;base64,"
    geojson_result = geojson_place(place).to_json
    dataurl + Base64.strict_encode64(geojson_result)
  end

private

  def geojson_place(place)
    {
      type: "FeatureCollection",
      features: [
        {
          type: "Feature",
          geometry: {
            type: "Point",
            coordinates: [place.lng, place.lat],
          },
          properties: {},
        },
      ],
    }
  end
end
