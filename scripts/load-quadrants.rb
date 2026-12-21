# frozen_string_literal: true

# Loads Portland's quadrants and neighborhoods into discourse-directory.
#
# With this repository at /tmp/pdx-ink inside the app container:
#
#   cd /var/www/discourse
#   bin/rails runner /tmp/pdx-ink/scripts/load-quadrants.rb           # dry run
#   APPLY=1 bin/rails runner /tmp/pdx-ink/scripts/load-quadrants.rb   # write
#
# Adds and updates only: existing neighborhoods are matched by name (case
# ignored) and grouped under their quadrant, nothing is deleted. Neighborhoods
# not in the city's list are reported so staff can rename or group them.
# Quadrant per neighborhood: City of Portland open data, majority of area
# (see data/README.md).

abort "Install discourse-directory first" if !defined?(DiscourseDirectory::District)

apply = ENV["APPLY"] == "1"
quadrants = %w[N NE SE S SW NW]
rows =
  File
    .readlines(File.expand_path("../data/portland-neighborhoods.tsv", __dir__), chomp: true)
    .drop(1)
    .map { |line| line.split("\t", 2) }
unknown = rows.map(&:first) - quadrants
abort "Unknown quadrants in data: #{unknown.uniq.join(", ")}" if unknown.any?

settings = {
  discourse_directory_city: "Portland",
  discourse_directory_district_label: "Quadrant",
  discourse_directory_district_label_plural: "Quadrants",
}
changes = []

ActiveRecord::Base.transaction do
  settings.each do |name, value|
    next if SiteSetting.public_send(name) == value

    changes << "setting #{name} = #{value.inspect}"
    SiteSetting.set_and_log(name, value, Discourse.system_user) if apply
  end

  districts =
    quadrants.each_with_index.to_h do |prefix, index|
      district =
        DiscourseDirectory::District.find_by(prefix:) ||
          DiscourseDirectory::District.new(prefix:, name: prefix, sort_order: index)
      changes << "add quadrant #{prefix}" if district.new_record?
      district.save! if apply
      [prefix, district]
    end

  existing = DiscourseDirectory::Neighborhood.all.index_by { |n| n.name.downcase }
  rows.each do |prefix, name|
    neighborhood = existing.delete(name.downcase) || DiscourseDirectory::Neighborhood.new(name:)
    district = districts.fetch(prefix)
    if neighborhood.new_record?
      changes << "add neighborhood #{name} (#{prefix})"
    elsif neighborhood.district_id != district.id || district.new_record?
      changes << "group #{neighborhood.name} under #{prefix}"
    else
      next
    end
    next if !apply

    neighborhood.district = district
    neighborhood.save!
  end

  existing.each_value do |neighborhood|
    puts "not in the city's list, left as is: #{neighborhood.name}"
  end
end

puts changes.empty? ? "nothing to change" : changes
puts apply ? "applied #{changes.size} changes" : "dry run: #{changes.size} changes; rerun with APPLY=1"
