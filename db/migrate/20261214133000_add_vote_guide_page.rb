class AddVoteGuidePage < ActiveRecord::Migration[7.2]
  def up
    change_table :site_customization_page_translations, bulk: true do |t|
      t.string :tally_heading
      t.text :tally_body
      t.text :tally_hint
    end
    add_column :site_customization_page_steps, :image_width, :string
    add_column :site_customization_page_step_translations, :image_alt, :string

    create_table :site_customization_page_examples do |t|
      t.integer :site_customization_page_id, null: false
      t.integer :position, null: false, default: 0
      t.string :number
      t.boolean :funded, null: false, default: false
      t.timestamps
    end
    add_index :site_customization_page_examples, :site_customization_page_id
    add_foreign_key :site_customization_page_examples, :site_customization_pages

    create_table :site_customization_page_example_translations do |t|
      t.integer :site_customization_page_example_id, null: false
      t.string :locale, null: false
      t.string :title
      t.string :votes
      t.string :price
      t.string :remainder
      t.timestamps
    end
    add_index :site_customization_page_example_translations,
              [:site_customization_page_example_id, :locale],
              unique: true,
              name: "index_page_example_translations_on_example_and_locale"
    add_foreign_key :site_customization_page_example_translations,
                    :site_customization_page_examples

    seed_vote_guide
  end

  def down
    SiteCustomization::Page.find_by(slug: "afstemning")&.destroy!
    drop_table :site_customization_page_example_translations
    drop_table :site_customization_page_examples
    remove_column :site_customization_page_step_translations, :image_alt
    remove_column :site_customization_page_steps, :image_width
    change_table :site_customization_page_translations, bulk: true do |t|
      t.remove :tally_heading, :tally_body, :tally_hint
    end
  end

  private

    def seed_vote_guide
      SiteCustomization::Page.reset_column_information
      SiteCustomization::Page::Translation.reset_column_information
      return if SiteCustomization::Page.exists?(slug: "afstemning")

      page = SiteCustomization::Page.new(slug: "afstemning", status: "published")
      page.translations.build(
        locale: "da",
        title: "Sådan stemmer man",
        subtitle: "Vejledning",
        steps_heading: "Fire trin",
        content: "Det tager få minutter at stemme. Du fordeler budgettet på de forslag, du helst vil se realiseret i dit område.",
        tally_heading: "Sådan tælles stemmerne",
        tally_body: "Forslagene får penge i rækkefølge efter flest stemmer. Hvis et forslag koster mere end det, der er tilbage, springes det over, og det næste forslag på listen får chancen. Eksemplet er fra Gammel Egå, hvor der var 400.000 kr. til området ved gadekæret, og 201 borgere stemte. Her ses nummer 10 til 17 af de 22 forslag:",
        tally_hint: "Sti/gangbro om gadekæret fik flere stemmer end QR-koderne, men kostede 120.000 kr., og der var kun 71.000 kr. tilbage. Derfor gik pengene videre til de næste forslag på listen. I alt fik 15 af de 22 forslag penge."
      )
      page.translations.build(
        locale: "en",
        title: "How to vote",
        subtitle: "Guide",
        steps_heading: "Four steps",
        content: "Voting takes a few minutes. You divide the budget between the proposals you most want to see happen in your area.",
        tally_heading: "How the votes are counted",
        tally_body: "Proposals receive money in order of most votes. If a proposal costs more than the amount left, it is skipped, and the next proposal on the list gets a chance. The example is from Gammel Egå, where there was 400,000 kr. for the area by the village pond, and 201 residents voted. Here you see numbers 10 to 17 of the 22 proposals:",
        tally_hint: "The path around the pond received more votes than the QR codes, but cost 120,000 kr., and only 71,000 kr. was left. The money therefore went to the next proposals on the list. In total, 15 of the 22 proposals received money."
      )
      page.save!

      [
        ["wide", "Find dit område", "Gå til \"Alle deltagerbudgetter\" og klik på dit lokalområde på kortet eller i listen.",
         "Find your area", "Go to \"All participatory budgets\" and click your local area on the map or in the list.",
         "Skærmbillede af kortet over deltagerbudgetter"],
        ["strip", "Log ind med MitID", "Klik på \"Log ind\" øverst til højre. Du logger sikkert ind med MitID for at kunne stemme.",
         "Log in with MitID", "Click \"Log in\" at the top right. You log in securely with MitID in order to vote.",
         "Skærmbillede af menulinjen, hvor knappen Log ind er markeret"],
        ["wide", "Læg forslag i kurven", "Klik på \"Læg i kurv\" ved de forslag, du vil stemme på. Kurven viser, hvor mange penge der er tilbage.",
         "Add proposals to the cart", "Click \"Add to cart\" on the proposals you want to vote for. The cart shows how much money is left.",
         "Skærmbillede af afstemningssiden med knappen Læg i kurv og kurven"],
        ["narrow", "Færdig", "Din stemme gemmes automatisk. Du kan ændre den, så længe afstemningen er åben.",
         "Done", "Your vote is saved automatically. You can change it while voting is open.",
         "Skærmbillede af kurven med beskeden om, at stemmen gemmes automatisk"]
      ].each_with_index do |(width, da_title, da_body, en_title, en_body, alt), index|
        step = page.steps.build(position: index + 1, image_width: width)
        I18n.with_locale(:da) { step.title = da_title; step.body = da_body; step.image_alt = alt }
        I18n.with_locale(:en) { step.title = en_title; step.body = en_body; step.image_alt = alt }
        step.save!
      end

      [
        ["10", true, "Bænketrappe ved petanquebanen", "78", "50.000 kr.", "75.000 kr."],
        ["11", true, "Redningsudstyr ved gadekæret", "77", "4.000 kr.", "71.000 kr."],
        ["12", false, "Sti/gangbro om gadekæret", "73", "120.000 kr.", "For dyrt – springes over"],
        ["13", true, "QR koder om Gl. Egås historie", "71", "10.000 kr.", "61.000 kr."],
        ["14", true, "Fitnessredskaber i naturlige materialer", "67", "50.000 kr.", "11.000 kr."],
        ["15", false, "Petanquebanen restaureres og mindskes", "65", "40.000 kr.", "For dyrt – springes over"],
        ["16", true, "Vandtæt opslagstavle", "61", "10.000 kr.", "1.000 kr."],
        ["17", false, "Legeplads i naturlige materialer", "55", "215.000 kr.", "For dyrt – springes over"]
      ].each_with_index do |(number, funded, title, votes, price, remainder), index|
        example = page.examples.build(position: index + 1, number: number, funded: funded)
        I18n.with_locale(:da) { example.title = title; example.votes = votes; example.price = price; example.remainder = remainder }
        skipped = funded ? remainder : "Too expensive – skipped"
        I18n.with_locale(:en) { example.title = title; example.votes = votes; example.price = price; example.remainder = skipped }
        example.save!
      end
    end
end
