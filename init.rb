require 'redmine'
require_relative 'lib/redmine_chatwork_notify/hooks'
require_relative 'lib/redmine_chatwork_notify/notifier'

Redmine::Plugin.register :redmine_chatwork_notify do
  name        'Redmine ChatWork Notify'
  author      'Gracetory LLC.'
  description 'チケット作成・編集時にChatWorkへ任意で通知するプラグイン'
  version     '1.0.0'
  url         ''
  author_url  ''

  requires_redmine version_or_higher: '6.0.0'

  new_format_default = <<~'MSG'
[info][title]
【新規チケット】#{{issue_id}} {{title}}
プロジェクト: {{project}}
トラッカー: {{tracker}} / ステータス: {{status}}
担当者: {{assigned_to}}
URL: {{url}}[/title]
{{description}}[/info]
  MSG

  edit_format_default = <<~'MSG'
[info][title]【チケット更新】#{{issue_id}} {{title}}
プロジェクト: {{project}}
トラッカー: {{tracker}} / ステータス: {{status}}
担当者: {{assigned_to}}
URL: {{url}}[/title]
{{comment}}[/info]
  MSG

  settings default: {
    'api_token'       => '',
    'default_room_id' => '',
    'new_format'      => new_format_default.strip,
    'edit_format'     => edit_format_default.strip
  },
  partial: 'settings/chatwork_notify_settings'
end
