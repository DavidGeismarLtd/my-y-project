// app/javascript/channels/chat_channel.js
import consumer from "./consumer"
document.addEventListener("DOMContentLoaded", function (event) {
  // fetch organization id
  const organizationID = document.getElementById("organization-wrapper").dataset.organizationId
  debugger
  consumer.subscriptions.create({
    channel: "OrganizationChannel",
    organization_id: organizationID
  },{
    connected() {
      console.log('connected')
    },
    received(data) {
      alert("hey")
      const budgetSpentCents = parseInt(data['budget_spent_cents'])
      const budgetSpentUnit = budgetSpentCents / 100.0
      const trainingBudgetTotal = document.getElementById('training-budget-total')
      const currentTrainingBudgetTotal = parseInt(trainingBudgetTotal.textContent)
      trainingBudgetTotal.textContent = currentTrainingBudgetTotal + budgetSpentUnit
    }
  })
})
