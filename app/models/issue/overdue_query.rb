class Issue::OverdueQuery < ApplicationQuery
  def call(days: 0)
    relation
      .open_or_in_progress
      .where.not(due_date: nil)
      .where("due_date < ?", days.days.ago.to_date)
      .order(:due_date)
  end
end
