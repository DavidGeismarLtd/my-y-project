module RegisterHelper
  def preselected_plan?(plan)
    plan.id.to_s == session['account_infos']['plan_id']
  end
end
