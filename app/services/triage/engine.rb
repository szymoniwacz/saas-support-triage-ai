module Triage
  class Engine
    def call(_ticket)
      raise NotImplementedError, "#{self.class} must implement #call"
    end
  end
end
