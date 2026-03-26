class Issue::StatusUpdater
  private attr_reader :issue, :member

  def initialize(issue, member:)
    @issue = issue
    @member = member
  end

  def call(new_status)
    from = issue.status

    issue.update!(
      status: new_status,
      resolved_at: resolved_at_for(new_status)
    )

    issue.events.create!(
      member:,
      action: :status_changed,
      from_value: from,
      to_value: new_status
    )
  end

  private

  def resolved_at_for(new_status)
    return issue.resolved_at if issue.resolved_at.present?

    Time.current if new_status.to_s.in?(%w[resolved closed])
  end
end
