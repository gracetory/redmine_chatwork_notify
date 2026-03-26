module RedmineChatworkNotify
  class Hooks < Redmine::Hook::ViewListener
    # -----------------------------------------------------------------------
    # チケット新規作成・編集フォームの末尾にChatWork通知UIを差し込む
    # hook: view_issues_form_details_bottom
    # このhookはRedmineの _form.html.erb に定義されており、
    # 新規作成(issues/new) と編集(issues/edit) の両方で呼ばれる。
    # -----------------------------------------------------------------------
    def view_issues_form_details_bottom(context = {})
      # APIトークン未設定の場合は表示しない
      token = Setting.plugin_redmine_chatwork_notify[:api_token].to_s.strip
      return '' if token.empty?

      controller      = context[:controller]
      default_room_id = Setting.plugin_redmine_chatwork_notify[:default_room_id].to_s

      controller.send(:render_to_string, {
        partial: 'hooks/chatwork_notify_form',
        locals: { room_id: default_room_id }
      })
    end

    # -----------------------------------------------------------------------
    # チケット新規作成後に通知を送信
    # hook: controller_issues_new_after_save
    # context: { :issue => issue, :params => params }
    # -----------------------------------------------------------------------
    def controller_issues_new_after_save(context = {})
      issue  = context[:issue]
      params = context[:params]

      notify  = params.dig(:chatwork_notify, :enabled).to_s == '1'
      return unless notify

      room_id = params.dig(:chatwork_notify, :room_id).to_s.strip
      room_id = Setting.plugin_redmine_chatwork_notify[:default_room_id].to_s if room_id.empty?
      return if room_id.empty?

      fmt = Setting.plugin_redmine_chatwork_notify[:new_format].to_s

      RedmineChatworkNotify::Notifier.new(
        issue,
        room_id:         room_id,
        format_template: fmt
      ).notify
    end

    # -----------------------------------------------------------------------
    # チケット編集後に通知を送信
    # hook: controller_issues_edit_after_save
    # context: { :issue => issue, :journal => journal, :params => params }
    # -----------------------------------------------------------------------
    def controller_issues_edit_after_save(context = {})
      issue   = context[:issue]
      journal = context[:journal]
      params  = context[:params]

      notify  = params.dig(:chatwork_notify, :enabled).to_s == '1'
      return unless notify

      room_id = params.dig(:chatwork_notify, :room_id).to_s.strip
      room_id = Setting.plugin_redmine_chatwork_notify[:default_room_id].to_s if room_id.empty?
      return if room_id.empty?

      fmt     = Setting.plugin_redmine_chatwork_notify[:edit_format].to_s
      comment = journal&.notes.to_s

      Thread.new do
        RedmineChatworkNotify::Notifier.new(
          issue,
          room_id:         room_id,
          format_template: fmt,
          comment:         comment
        ).notify
      end
    end
  end
end