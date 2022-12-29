local widget = require "widgets/widget"

local Musha_Sleep_StatusDisplay = Class(widget, function(self, owner)
    widget._ctor(self, "sleep")
    self.owner = owner
end)

return Musha_Sleep_StatusDisplay