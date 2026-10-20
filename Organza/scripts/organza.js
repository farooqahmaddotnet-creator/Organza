/* ============================================================
   Organzza - shared jQuery behaviour
   jQuery 3.x is loaded on every page via Site.Master.
   ============================================================ */
(function ($) {
    'use strict';

    $(function () {
        // Mark the active sidebar link based on the current URL.
        var path = window.location.pathname.toLowerCase();
        $('.sidebar a.nav-link').each(function () {
            var href = $(this).attr('href');
            if (!href) return;
            var target = href.toLowerCase().split('?')[0];
            if (target !== '/' && path.indexOf(target) !== -1) {
                $(this).addClass('active');
            }
        });

        // Confirm destructive actions (delete/reject) before postback.
        $(document).on('click', '[data-confirm]', function (e) {
            var msg = $(this).attr('data-confirm') || 'Are you sure?';
            if (!window.confirm(msg)) {
                e.preventDefault();
                return false;
            }
            return true;
        });

        // Auto-hide transient messages after 6 seconds.
        window.setTimeout(function () {
            $('.msg').fadeOut(400);
        }, 6000);

        // Numeric-only input helpers
        $(document).on('keypress', '[data-numeric]', function (e) {
            var ch = String.fromCharCode(e.which);
            if (!/[0-9.]/.test(ch)) return false;
            return true;
        });

        // Focus the first text input on simple forms
        $('.js-focus-first :input:visible:enabled').first().focus();
    });

    /* ---------- Module: Chat (jQuery AJAX polling via ChatApi.ashx) ---------- */
    window.OrganzaChat = {
        pollTimer: null,
        lastMessageId: 0,
        contactId: 0,
        roomId: 0,
        mode: 'user', // 'user' or 'room'
        started: false,

        start: function (options) {
            var self = this;
            this.contactId = options.contactId || 0;
            this.roomId = options.roomId || 0;
            this.mode = options.mode || 'user';
            this.lastMessageId = options.lastMessageId || 0;
            this.apiUrl = options.apiUrl || '/Chat/ChatApi.ashx';

            if (!this.contactId && !this.roomId) return;

            this.started = true;
            this.refresh();

            if (this.pollTimer) clearInterval(this.pollTimer);
            this.pollTimer = setInterval(function () {
                self.refresh();
            }, 4000);
        },

        stop: function () {
            if (this.pollTimer) clearInterval(this.pollTimer);
            this.pollTimer = null;
            this.started = false;
        },

        refresh: function () {
            var self = this;
            $.ajax({
                url: this.apiUrl,
                type: 'GET',
                dataType: 'json',
                data: {
                    action: 'fetch',
                    contactId: this.contactId,
                    roomId: this.roomId,
                    afterId: this.lastMessageId
                },
                success: function (res) {
                    if (!res || res.error) return;
                    if (res.messages && res.messages.length) {
                        self.renderMessages(res.messages);
                        var maxId = self.lastMessageId;
                        for (var i = 0; i < res.messages.length; i++) {
                            if (res.messages[i].id > maxId) maxId = res.messages[i].id;
                        }
                        self.lastMessageId = maxId;
                    }
                    if (typeof res.unreadCount === 'number' && window.OrganzaBadge) {
                        window.OrganzaBadge(res.unreadCount);
                    }
                }
            });
        },

        send: function (text, callback) {
            var self = this;
            if (!text || !$.trim(text)) return false;
            $.ajax({
                url: this.apiUrl,
                type: 'POST',
                dataType: 'json',
                data: {
                    action: 'send',
                    contactId: this.contactId,
                    roomId: this.roomId,
                    message: text
                },
                success: function (res) {
                    if (res && !res.error) {
                        self.lastMessageId = Math.max(self.lastMessageId, res.messageId || 0);
                        self.refresh();
                        if (callback) callback(res);
                    } else if (res && res.error) {
                        window.alert(res.error);
                    }
                }
            });
            return true;
        },

        renderMessages: function (messages) {
            var box = $('#chatMessages');
            if (!box.length) return;
            var atBottom = (box[0].scrollHeight - box.scrollTop() - box.height()) < 60;
            for (var i = 0; i < messages.length; i++) {
                var m = messages[i];
                var mine = m.senderId === window.OrganzaUserEmpId;
                var html = $('<div class="msg-bubble ' + (mine ? 'mine' : 'theirs') + '"></div>');
                html.append($('<div></div>').text(m.senderName));
                html.append($('<div></div>').text(m.message));
                html.append($('<span class="meta"></span>').text(m.sentOn));
                box.append(html);
            }
            if (atBottom) box.scrollTop(box[0].scrollHeight);
        }
    };

    /* ---------- Module: Attendance clock (check-in / check-out) ---------- */
    window.OrganzaAttendance = {
        init: function (options) {
            var $status = $(options.statusLabel);
            var $btnIn = $(options.btnCheckIn);
            var $btnOut = $(options.btnCheckOut);
            var state = options.state || 'none'; // none | in | out

            function apply(state) {
                if (state === 'in') {
                    $status.text('Checked In');
                    $status.removeClass().addClass('badge badge-present');
                    $btnIn.addClass('hidden');
                    $btnOut.removeClass('hidden');
                } else if (state === 'out') {
                    $status.text('Checked Out');
                    $status.removeClass().addClass('badge badge-approved');
                    $btnIn.addClass('hidden');
                    $btnOut.addClass('hidden');
                } else {
                    $status.text('Not Checked In');
                    $status.removeClass().addClass('badge badge-pending');
                    $btnIn.removeClass('hidden');
                    $btnOut.addClass('hidden');
                }
            }

            apply(state);
            $(options.clockLabel).text(new Date().toLocaleString());
            setInterval(function () {
                $(options.clockLabel).text(new Date().toLocaleString());
            }, 1000);
        }
    };

}(jQuery));
