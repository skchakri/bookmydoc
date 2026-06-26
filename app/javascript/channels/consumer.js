// Shared ActionCable consumer. Connects using the URL advertised by
// <%= action_cable_meta_tag %> in the page <head>.
import { createConsumer } from "@rails/actioncable"

export default createConsumer()
