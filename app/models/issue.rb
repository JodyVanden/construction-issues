class Issue < ApplicationRecord
  # Associations
  belongs_to :project,     counter_cache: true
  belongs_to :location,    counter_cache: true
  belongs_to :reported_by, class_name: "Member"
  belongs_to :assigned_to, class_name: "Member", optional: true
  has_many :photos,   dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :events,   dependent: :destroy

  # Enums
  enum :category, %w[structural electrical plumbing finishing waterproofing other].index_by(&:itself)
  enum :severity, %w[critical major minor].index_by(&:itself)
  enum :status,   %w[open in_progress resolved closed].index_by(&:itself)

  # Normalizes
  normalizes :title, with: ->(t) { t.strip }

  # Validations
  validates :title, :category, :severity, :status, presence: true
  validates :reference, uniqueness: {scope: :project_id}, allow_nil: true

  # Scopes
  scope :recent,            -> { order(created_at: :desc) }
  scope :open_or_in_progress, -> { where(status: %w[open in_progress]) }
  scope :overdue,           -> { open_or_in_progress.where("due_date < ?", Date.today) }

  # Callbacks
  before_create do
    self.reference  ||= Issue::ReferenceGenerator.call(project)
    self.reported_at ||= Time.current
  end

  # Delegates
  delegate :name, to: :location, prefix: true
  delegate :name, to: :project,  prefix: true

  # Public methods
  def days_open
    end_date = resolved_at&.to_date || Date.today
    (end_date - reported_at.to_date).to_i
  end

  def overdue?
    open_or_in_progress? && due_date.present? && due_date < Date.today
  end

  def open_or_in_progress?
    status.in?(%w[open in_progress])
  end
end
