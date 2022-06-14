// app/javascript/channels/chat_channel.js
import consumer from "./consumer"

consumer.subscriptions.create({ channel: "OrganizationCreditsChannel", organization: "1" })
