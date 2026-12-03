# frozen_string_literal: true

require_dependency Rails.root.join(
  "app",
  "components",
  "budgets",
  "map_component"
).to_s

class Budgets::MapComponent < ApplicationComponent
  private

    def map_location
      MapLocation.new(
        latitude: budget.map_latitude,
        longitude: budget.map_longitude,
        zoom: budget.map_zoom
      )
    end
end
