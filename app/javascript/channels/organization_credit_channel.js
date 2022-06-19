// app/javascript/channels/chat_channel.js
import consumer from "./consumer"

consumer.subscriptions.create("OrganizationCreditsChannel",{
  connected() {
    console.log('connected')
  },
  received(data) {
    console.log(data)
  }
})
