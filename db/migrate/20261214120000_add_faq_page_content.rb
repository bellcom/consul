class AddFaqPageContent < ActiveRecord::Migration[7.2]
  def up
    add_column :site_customization_page_translations, :steps_heading, :string

    create_table :site_customization_page_steps do |t|
      t.integer :site_customization_page_id, null: false
      t.integer :position, null: false, default: 0
      t.boolean :highlighted, null: false, default: false
      t.timestamps
    end
    add_index :site_customization_page_steps, :site_customization_page_id
    add_foreign_key :site_customization_page_steps, :site_customization_pages

    create_table :site_customization_page_step_translations do |t|
      t.integer :site_customization_page_step_id, null: false
      t.string :locale, null: false
      t.string :title
      t.text :body
      t.timestamps
    end
    add_index :site_customization_page_step_translations,
              [:site_customization_page_step_id, :locale],
              unique: true,
              name: "index_page_step_translations_on_step_and_locale"
    add_foreign_key :site_customization_page_step_translations,
                    :site_customization_page_steps

    create_table :site_customization_page_questions do |t|
      t.integer :site_customization_page_id, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :site_customization_page_questions, :site_customization_page_id
    add_foreign_key :site_customization_page_questions, :site_customization_pages

    create_table :site_customization_page_question_translations do |t|
      t.integer :site_customization_page_question_id, null: false
      t.string :locale, null: false
      t.string :question
      t.text :answer
      t.timestamps
    end
    add_index :site_customization_page_question_translations,
              [:site_customization_page_question_id, :locale],
              unique: true,
              name: "index_page_question_translations_on_question_and_locale"
    add_foreign_key :site_customization_page_question_translations,
                    :site_customization_page_questions

    seed_faq_page
  end

  def down
    SiteCustomization::Page.find_by(slug: "faq")&.destroy!
    drop_table :site_customization_page_question_translations
    drop_table :site_customization_page_questions
    drop_table :site_customization_page_step_translations
    drop_table :site_customization_page_steps
    remove_column :site_customization_page_translations, :steps_heading
  end

  private

    def seed_faq_page
      SiteCustomization::Page.reset_column_information
      SiteCustomization::Page::Translation.reset_column_information
      return if SiteCustomization::Page.exists?(slug: "faq")

      page = SiteCustomization::Page.new(slug: "faq", status: "published")
      page.translations.build(
        locale: "da",
        title: "Hvad er et deltagerbudget?",
        subtitle: "Sådan fungerer det",
        steps_heading: "Fra idé til virkelighed",
        content: "Et deltagerbudget er en metode til at fordele kommunale midler, hvor borgerne selv foreslår og stemmer om, hvad et lokalt budget skal bruges til, inden for et fast tema og område."
      )
      page.translations.build(
        locale: "en",
        title: "What is a participatory budget?",
        subtitle: "How it works",
        steps_heading: "From idea to reality",
        content: "A participatory budget is a way to distribute municipal funds, where residents propose and vote on what a local budget should be spent on, within a set theme and area."
      )
      page.save!

      [
        ["Information", "Alle i området får besked i Digital Post, når et deltagerbudget starter.", false,
         "Information", "Everyone in the area is told in Digital Post when a participatory budget starts."],
        ["Indsamling af forslag", "Borgerne stiller forslag på sitet og ved borgermøder. Du deltager her.", true,
         "Collecting proposals", "Residents submit proposals on the site and at public meetings. You take part here."],
        ["Gennemgang", "Kommunen og fællesrådet gennemgår forslagene og samler dem, der ligner hinanden.", false,
         "Review", "The municipality and the local council review the proposals and combine those that are alike."],
        ["Afstemning", "Området stemmer om forslagene. Du deltager her.", true,
         "Vote", "The area votes on the proposals. You take part here."],
        ["Resultat og realisering", "De valgte projekter bliver til virkelighed i lokalområdet.", false,
         "Result and delivery", "The selected projects become reality in the local area."]
      ].each_with_index do |(da_title, da_body, highlighted, en_title, en_body), index|
        step = page.steps.build(position: index + 1, highlighted: highlighted)
        I18n.with_locale(:da) { step.title = da_title; step.body = da_body }
        I18n.with_locale(:en) { step.title = en_title; step.body = en_body }
        step.save!
      end

      [
        ["Hvem kan oprette forslag og stemme?",
         "Alle borgere i Aarhus Kommune med MitID kan oprette forslag og stemme på deltagerbudgetter i deres eget lokalområde. Har du ikke MitID, er du velkommen til at kontakte os.",
         "Who can submit proposals and vote?",
         "All residents in Aarhus Municipality with MitID can submit proposals and vote on participatory budgets in their own local area. If you do not have MitID, you are welcome to contact us."],
        ["Hvordan udvælges et deltagerbudget?",
         "Et deltagerbudget udvælges og afgrænses i et tæt samarbejde mellem Aarhus Kommune og det lokale fællesråd, både i tema, område og budget.",
         "How is a participatory budget chosen?",
         "A participatory budget is chosen and defined in close cooperation between Aarhus Municipality and the local council, in theme, area and budget."],
        ["Hvor kommer pengene fra?",
         "Midlerne kommer fra Oplandspuljen, som udvikler lokalområderne uden for Ringvejen.",
         "Where does the money come from?",
         "The funds come from Oplandspuljen, which develops the local areas outside Ringvejen."]
      ].each_with_index do |(da_question, da_answer, en_question, en_answer), index|
        item = page.questions.build(position: index + 1)
        I18n.with_locale(:da) { item.question = da_question; item.answer = da_answer }
        I18n.with_locale(:en) { item.question = en_question; item.answer = en_answer }
        item.save!
      end
    end
end
