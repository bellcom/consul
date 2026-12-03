# frozen_string_literal: true

target_host = ENV["TARGET_HOST"].to_s.sub(%r{/$}, "")
apply = ENV["APPLY"] == "1"

if target_host.empty?
  abort "TARGET_HOST mangler, fx TARGET_HOST=https://consul01.bellcom.dk"
end

source_hosts = [
  "https://www.sammenomaarhus.dk",
  "https://sammenomaarhus.dk",
  "http://www.sammenomaarhus.dk",
  "http://sammenomaarhus.dk"
].freeze

targets = {
  "admin_notifications" => %w[
    link
  ],
  "budget_investment_translations" => %w[
    description
  ],
  "budget_phase_translations" => %w[
    description
    summary
    main_link_url
  ],
  "budget_translations" => %w[
    main_link_url
  ],
  "comment_translations" => %w[
    body
  ],
  "i18n_content_translations" => %w[
    value
  ],
  "legislation_process_translations" => %w[
    description
    homepage
  ],
  "settings" => %w[
    value
  ],
  "site_customization_content_blocks" => %w[
    body
  ],
  "site_customization_page_translations" => %w[
    title
    content
  ],
  "widget_cards" => %w[
    link_url
  ]
}.freeze

connection = ActiveRecord::Base.connection

puts "=== BELLCOM INTERNAL URL REWRITE ==="
puts "target=#{target_host}"
puts "mode=#{apply ? 'APPLY' : 'DRY-RUN'}"
puts

total = 0

ActiveRecord::Base.transaction do
  targets.each do |table, columns|
    columns.each do |column|
      table_q = connection.quote_table_name(table)
      column_q = connection.quote_column_name(column)

      conditions = source_hosts.map do |host|
        "CAST(#{column_q} AS text) ILIKE #{connection.quote("%#{host}%")}"
      end.join(" OR ")

      count = connection.select_value(
        "SELECT COUNT(*) FROM #{table_q} WHERE #{conditions}"
      ).to_i

      next if count.zero?

      total += count
      puts "#{table}.#{column}: #{count}"

      next unless apply

      expression = column_q

      source_hosts.each do |host|
        expression =
          "replace(#{expression}, " \
          "#{connection.quote(host)}, " \
          "#{connection.quote(target_host)})"
      end

      connection.execute(
        "UPDATE #{table_q} " \
        "SET #{column_q} = #{expression} " \
        "WHERE #{conditions}"
      )
    end
  end

  raise ActiveRecord::Rollback unless apply
end

puts
puts "Samlet antal berørte rækker/felter: #{total}"

if apply
  puts "Ændringer gennemført."
else
  puts "Ingen ændringer foretaget."
  puts "Kør igen med APPLY=1 for at udføre ændringerne."
end
