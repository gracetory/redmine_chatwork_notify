require 'net/http'
require 'uri'
require 'cgi'

module RedmineChatworkNotify
  class Notifier
    CHATWORK_API_BASE = 'https://api.chatwork.com/v2'.freeze

    # プレースホルダー一覧（設定画面の説明にも使用）
    PLACEHOLDERS = {
      '{{issue_id}}'    => 'チケット番号',
      '{{title}}'       => 'チケットタイトル',
      '{{url}}'         => 'チケットURL',
      '{{project}}'     => 'プロジェクト名',
      '{{tracker}}'     => 'トラッカー',
      '{{status}}'      => 'ステータス',
      '{{priority}}'    => '優先度',
      '{{assigned_to}}' => '担当者',
      '{{author}}'      => '作成者',
      '{{description}}' => '本文（説明）',
      '{{comment}}'     => 'コメント（注記）',
      '{{due_date}}'    => '期日'
    }.freeze

    def initialize(issue, room_id:, format_template:, comment: nil)
      @issue    = issue
      @room_id  = room_id.to_s.strip
      @template = format_template.to_s
      @comment  = comment.to_s
    end

    def notify
      return false if @room_id.empty?

      token = Setting.plugin_redmine_chatwork_notify[:api_token].to_s.strip
      return false if token.empty?

      message = build_message
      post_to_chatwork(token, @room_id, message)
    end

    # フォーマットテンプレートをバインドしてメッセージを生成
    def build_message
      url = build_url

      msg = @template.dup
      msg.gsub!('{{issue_id}}',    @issue.id.to_s)
      msg.gsub!('{{title}}',       @issue.subject.to_s)
      msg.gsub!('{{url}}',         url)
      msg.gsub!('{{project}}',     @issue.project.name.to_s)
      msg.gsub!('{{tracker}}',     @issue.tracker.name.to_s)
      msg.gsub!('{{status}}',      @issue.status.name.to_s)
      msg.gsub!('{{priority}}',    @issue.priority.name.to_s)
      msg.gsub!('{{assigned_to}}', @issue.assigned_to&.name.to_s)
      msg.gsub!('{{author}}',      @issue.author&.name.to_s)
      msg.gsub!('{{description}}', @issue.description.to_s)
      msg.gsub!('{{comment}}',     @comment)
      msg.gsub!('{{due_date}}',    @issue.due_date&.strftime('%Y/%m/%d').to_s)
      msg
    end

    private

    def build_url
      host_name = Setting.host_name.to_s
      protocol  = Setting.protocol.to_s

      if host_name =~ /\A(https?:\/\/)?(.+?)(:(\d+))?(\/.*?)?\z/i
        host   = Regexp.last_match(2)
        port   = Regexp.last_match(4)
        prefix = Regexp.last_match(5)
        Rails.application.routes.url_for(
          @issue.event_url(host: host, protocol: protocol, port: port, script_name: prefix)
        )
      else
        Rails.application.routes.url_for(
          @issue.event_url(host: host_name, protocol: protocol)
        )
      end
    rescue StandardError => e
      Rails.logger.warn("[redmine_chatwork_notify] build_url error: #{e.message}")
      ''
    end

    def post_to_chatwork(token, room_id, message)
      uri  = URI.parse("#{CHATWORK_API_BASE}/rooms/#{room_id}/messages")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl      = true
      http.verify_mode  = OpenSSL::SSL::VERIFY_PEER
      http.open_timeout = 5
      http.read_timeout = 10

      request = Net::HTTP::Post.new(uri.request_uri)
      request['X-ChatWorkToken'] = token
      request.set_form_data('body' => message)

      response = http.request(request)

      unless response.is_a?(Net::HTTPSuccess)
        Rails.logger.warn("[redmine_chatwork_notify] API error #{response.code}: #{response.body}")
        return false
      end

      Rails.logger.info("[redmine_chatwork_notify] Notified to room #{room_id}")
      true
    rescue StandardError => e
      Rails.logger.error("[redmine_chatwork_notify] Post failed: #{e.message}")
      false
    end
  end
end
