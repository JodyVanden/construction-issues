class Issue::FilterQuery < ApplicationQuery
  def call(filters = {})
    result = relation
    result = result.where(status: filters[:status])             if filters[:status].present?
    result = result.where(severity: filters[:severity])         if filters[:severity].present?
    result = result.where(category: filters[:category])         if filters[:category].present?
    result = result.where(location_id: filters[:location_id])   if filters[:location_id].present?
    result = result.where(assigned_to_id: filters[:assigned_to_id]) if filters[:assigned_to_id].present?
    result
  end
end
