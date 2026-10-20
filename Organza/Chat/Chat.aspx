<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="Chat.aspx.cs" Inherits="Organza.Chat.ChatPage" Title="Organzza Chat" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header">
        <div>
            <h1>Organzza Chat</h1>
            <div class="subtitle">Internal messaging with colleagues and chat rooms. Powered by jQuery AJAX + ADO.NET.</div>
        </div>
    </div>

    <asp:Label ID="lblMessage" runat="server" EnableViewState="false" />

    <div class="chat-layout">
        <div class="chat-contacts">
            <h3>Contacts</h3>
            <div class="tabs">
                <button type="button" id="tabPeople" class="active">People</button>
                <button type="button" id="tabRooms">Rooms</button>
            </div>
            <div class="contact-list" id="contactList">
                <asp:Repeater ID="rptPeople" runat="server">
                    <ItemTemplate>
                        <div class="contact-item js-contact" data-mode="user" data-id='<%# Eval("EmployeeId") %>'
                             data-name='<%# Eval("FullName") %>'>
                            <div><%# Eval("FullName") %></div>
                            <div class="meta"><%# Eval("Role") %> · <%# Eval("Designation") %></div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Repeater ID="rptRooms" runat="server" Visible="false">
                    <ItemTemplate>
                        <div class="contact-item js-contact" data-mode="room" data-id='<%# Eval("RoomId") %>'
                             data-name='<%# Eval("RoomName") %>'>
                            <div><%# Eval("RoomName") %></div>
                            <div class="meta">Group room</div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <div class="chat-window">
            <div class="chat-header">
                <span id="chatTitle">Select a contact or room to start chatting</span>
                <span class="text-muted" style="font-weight:400;font-size:0.8rem">polling every 4s via ChatApi.ashx</span>
            </div>
            <div class="chat-messages" id="chatMessages">
                <div class="msg-bubble theirs">
                    <div>Organzza Bot</div>
                    <div>Hello! Pick a colleague on the left to send a direct message, or switch to the Rooms tab for group chat.</div>
                    <span class="meta">now</span>
                </div>
            </div>
            <div class="chat-input">
                <input type="text" id="chatInput" placeholder="Type a message and press Enter…" maxlength="1000" />
                <button type="button" class="btn btn-accent" id="btnSend">Send</button>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="ScriptContent" runat="server">
    <script type="text/javascript">
        $(function () {
            var $contacts = $('.js-contact');
            var $tabPeople = $('#tabPeople');
            var $tabRooms = $('#tabRooms');
            var $title = $('#chatTitle');
            var $input = $('#chatInput');

            $tabPeople.on('click', function () {
                $tabPeople.addClass('active');
                $tabRooms.removeClass('active');
                $('.contact-item[data-mode="room"]').hide();
                $('.contact-item[data-mode="user"]').show();
            });
            $tabRooms.on('click', function () {
                $tabRooms.addClass('active');
                $tabPeople.removeClass('active');
                $('.contact-item[data-mode="user"]').hide();
                $('.contact-item[data-mode="room"]').show();
            });

            $('.contact-item[data-mode="room"]').hide();

            $contacts.on('click', function () {
                $contacts.removeClass('active');
                $(this).addClass('active');

                var mode = $(this).data('mode');
                var id = parseInt($(this).data('id'), 10) || 0;
                var name = $(this).data('name') || 'Chat';

                $('#chatMessages').empty();
                $title.text(name);

                window.OrganzaChat.stop();
                window.OrganzaChat.contactId = mode === 'user' ? id : 0;
                window.OrganzaChat.roomId = mode === 'room' ? id : 0;
                window.OrganzaChat.mode = mode;
                window.OrganzaChat.lastMessageId = 0;
                window.OrganzaChat.apiUrl = window.OrganzaChatApi || 'ChatApi.ashx';
                window.OrganzaChat.refresh();
                if (window.OrganzaChat.pollTimer) clearInterval(window.OrganzaChat.pollTimer);
                window.OrganzaChat.pollTimer = setInterval(function () {
                    window.OrganzaChat.refresh();
                }, 4000);
            });

            function send() {
                var text = $input.val();
                if (!text || !$.trim(text)) return;
                if (!window.OrganzaChat.contactId && !window.OrganzaChat.roomId) {
                    window.alert('Select a contact or room first.');
                    return;
                }
                window.OrganzaChat.send(text);
                $input.val('');
            }

            $('#btnSend').on('click', send);
            $input.on('keydown', function (e) {
                if (e.which === 13) {
                    e.preventDefault();
                    send();
                }
            });
        });
    </script>
</asp:Content>
