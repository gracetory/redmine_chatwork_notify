class ChatworkNotifyController < ApplicationController
  before_action :require_admin

  # POST /chatwork_notify/test
  def test
    token   = Setting.plugin_redmine_chatwork_notify[:api_token].to_s.strip
    room_id = params[:room_id].to_s.strip

    if token.empty?
      render json: { ok: false, message: 'APIトークンが設定されていません。' }, status: :unprocessable_entity
      return
    end

    if room_id.empty?
      render json: { ok: false, message: '送信先ルームIDが指定されていません。' }, status: :unprocessable_entity
      return
    end

    now     = Time.now.strftime('%Y/%m/%d %H:%M:%S')
    message = <<~MSG.strip
      [info][title]✅ Redmine ChatWork Notify - 疎通テスト[/title]このメッセージはRedmineプラグイン「redmine_chatwork_notify」からの接続テストです。
      送信日時: #{now}
      Redmineホスト: #{Setting.host_name}
      ルームID: #{room_id}[/info]
    MSG

    result = post_to_chatwork(token, room_id, message)

    if result[:ok]
      render json: { ok: true, message: "✅ 送信成功！ルームID: #{room_id} にメッセージを送りました。" }
    else
      render json: { ok: false, message: "❌ 送信失敗: #{result[:error]}" }, status: :bad_gateway
    end
  end

  private

  def post_to_chatwork(token, room_id, message)
    require 'net/http'
    require 'uri'

    uri  = URI.parse("https://api.chatwork.com/v2/rooms/#{room_id}/messages")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl      = true
    http.verify_mode  = OpenSSL::SSL::VERIFY_PEER
    http.open_timeout = 5
    http.read_timeout = 10

    request = Net::HTTP::Post.new(uri.request_uri)
    request['X-ChatWorkToken'] = token
    request.set_form_data('body' => message)

    response = http.request(request)

    if response.is_a?(Net::HTTPSuccess)
      { ok: true }
    else
      { ok: false, error: "HTTP #{response.code} - #{response.body}" }
    end
  rescue StandardError => e
    { ok: false, error: e.message }
  end
end
