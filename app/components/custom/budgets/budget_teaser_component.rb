class Budgets::BudgetTeaserComponent < ApplicationComponent
  delegate :wysiwyg, to: :helpers

  attr_reader :budget

  def initialize(budget)
    @budget = budget
  end

  def phase
    @phase ||= budget.current_phase
  end

  def start_date
    time_tag(phase.starts_at.to_date, format: :long) if phase.starts_at.present?
  end

  def end_date
    time_tag(phase.ends_at.to_date - 1.day, format: :long) if phase.ends_at.present?
  end
end
