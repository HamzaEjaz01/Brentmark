class BulletinSerializer
  include FastJsonapi::ObjectSerializer
  attributes :id, :created_at, :status

  belongs_to :user_notifiable, serializer: NotificationSerializer
end
