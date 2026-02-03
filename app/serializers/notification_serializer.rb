class NotificationSerializer
  include FastJsonapi::ObjectSerializer
  attributes :id, :subject, :message
end
