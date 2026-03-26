# Pagy v43 — require the offset paginator for use in controllers
require "pagy/toolbox/paginators/offset"
require "pagy/classes/request"

Pagy::OPTIONS[:limit] = 25
