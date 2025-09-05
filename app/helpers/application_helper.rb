module ApplicationHelper
  def paginate_with_params(collection, params = {})
    paginate collection, params: params
  end
end
