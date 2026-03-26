class Issue::ReferenceGenerator
  private attr_reader :project

  def initialize(project)
    @project = project
  end

  def self.call(project)
    new(project).call
  end

  def call
    Issue.transaction do
      # Lock the project row to serialize concurrent issue creation for the same project
      Project.lock.find(project.id)

      last_num = Issue.where(project:)
                      .maximum(:reference)
                      &.then { |ref| ref.scan(/\d+/).last.to_i } || 0

      format("ISS-%03d", last_num + 1)
    end
  end
end
