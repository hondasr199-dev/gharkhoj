/// Central demo dataset — every screen renders from these seeds so the whole
/// product loop is explorable without a backend:
/// buyer inquires → lead appears in agent CRM → viewing books into calendar
/// → deal converts → offers/negotiation → commission box.
///
/// Timestamps are relative to "now" so Today lists always have content.
/// Replaced wholesale by Supabase-backed repositories in sprint 2 (spec §13).
library;

import '../../features/admin/domain/moderation.dart';
import '../../features/chat/domain/chat.dart';
import '../../features/deals/domain/deal.dart';
import '../../features/leads/domain/lead.dart';
import '../../features/notifications/domain/app_notification.dart';
import '../../features/saved/domain/saved_search.dart';

/// [d] days ago (negative = future) at [hour]:[minute].
DateTime _at(int d, {int hour = 10, int minute = 0}) {
  final base = DateTime.now().subtract(Duration(days: d));
  return DateTime(base.year, base.month, base.day, hour, minute);
}

DateTime _minsAgo(int m) => DateTime.now().subtract(Duration(minutes: m));

List<Lead> seedLeads() => [
      Lead(
        id: 'l1',
        clientName: 'Rahul Mehta',
        phone: '98XXXXXXXX',
        propertyId: 'p1',
        propertyTitle: '3 BHK · Green Meadows, Bodakdev',
        budgetMin: 16000000,
        budgetMax: 19000000,
        source: 'in_app',
        status: LeadStatus.incoming,
        timeline: [
          TimelineEvent(
            kind: TimelineKind.message,
            text: '"Is the price negotiable?"',
            at: _minsAgo(120),
          ),
        ],
        nextFollowUp: _at(-1, hour: 10),
        createdAt: _minsAgo(130),
        lastActivityAt: _minsAgo(2),
      ),
      Lead(
        id: 'l2',
        clientName: 'S. Patel',
        phone: '97XXXXXXXX',
        propertyId: 'p2',
        propertyTitle: '2 BHK · Sunrise Enclave, Bopal',
        budgetMin: 8000000,
        budgetMax: 9000000,
        source: 'call',
        status: LeadStatus.contacted,
        timeline: [
          TimelineEvent(
            kind: TimelineKind.note,
            text: 'Prefers east-facing; needs bank pre-approval',
            at: _at(1, hour: 15),
          ),
        ],
        nextFollowUp: _at(0, hour: 16),
        createdAt: _at(1),
        lastActivityAt: _at(1, hour: 15),
      ),
      Lead(
        id: 'l3',
        clientName: 'Meena Joshi',
        phone: '96XXXXXXXX',
        propertyId: 'p3',
        propertyTitle: '3 BHK rental · Shreeji Greens, Thaltej',
        budgetMin: 40000,
        budgetMax: 50000,
        source: 'in_app',
        status: LeadStatus.qualified,
        timeline: [
          TimelineEvent(
            kind: TimelineKind.message,
            text: '"Can we visit this weekend?"',
            at: _minsAgo(180),
          ),
        ],
        nextFollowUp: _at(-2, hour: 11),
        createdAt: _at(3),
        lastActivityAt: _minsAgo(180),
      ),
      Lead(
        id: 'l4',
        clientName: 'Arvind Bhatt',
        phone: '95XXXXXXXX',
        propertyId: 'p8',
        propertyTitle: '3 BHK · Grand Palazzo, Bopal',
        budgetMin: 9000000,
        budgetMax: 9500000,
        source: 'whatsapp',
        status: LeadStatus.viewingSet,
        timeline: [
          TimelineEvent(
            kind: TimelineKind.viewing,
            text: 'Viewing confirmed — Sat 11:00 AM',
            at: _at(1, hour: 17),
          ),
        ],
        createdAt: _at(4),
        lastActivityAt: _at(1, hour: 17),
      ),
      Lead(
        id: 'l5',
        clientName: 'Priya Nair',
        phone: '94XXXXXXXX',
        propertyId: 'p5',
        propertyTitle: '4 BHK Villa · Lakeview, Satellite',
        budgetMin: 30000000,
        budgetMax: 32000000,
        source: 'referral',
        status: LeadStatus.negotiating,
        timeline: [
          TimelineEvent(
            kind: TimelineKind.note,
            text: 'Loan pre-approval in process with HDFC',
            at: _at(2, hour: 12),
          ),
        ],
        createdAt: _at(6),
        lastActivityAt: _at(2, hour: 12),
      ),
      Lead(
        id: 'l6',
        clientName: 'Kiran Desai',
        phone: '99XXXXXXXX',
        propertyId: 'p10',
        propertyTitle: 'Shop · Maninagar',
        source: 'referral',
        status: LeadStatus.won,
        timeline: [
          TimelineEvent(
            kind: TimelineKind.deal,
            text: 'Deal closed at Rs 64,00,000',
            at: _at(8, hour: 16),
          ),
        ],
        createdAt: _at(20),
        lastActivityAt: _at(8, hour: 16),
      ),
      Lead(
        id: 'l7',
        clientName: 'Jay Shah',
        phone: '98XXXXXXXX',
        propertyId: 'p9',
        propertyTitle: 'Plot · Shela',
        source: 'in_app',
        status: LeadStatus.lost,
        timeline: [
          TimelineEvent(
            kind: TimelineKind.note,
            text: 'Lost — chose a plot closer to work',
            at: _at(15, hour: 14),
          ),
        ],
        createdAt: _at(15),
        lastActivityAt: _at(15, hour: 14),
      ),
    ];

List<Viewing> seedViewings() => [
      Viewing(
        id: 'v1',
        propertyId: 'p1',
        propertyTitle: '3 BHK · Green Meadows, Bodakdev',
        clientName: 'Rahul Mehta',
        agentName: 'Kunal Mehta',
        scheduledAt: _at(0, hour: 11),
        status: ViewingStatus.requested,
        note: 'Interested in the east-facing unit',
      ),
      Viewing(
        id: 'v2',
        propertyId: 'p8',
        propertyTitle: '3 BHK · Grand Palazzo, Bopal',
        clientName: 'The Joshi family',
        agentName: 'Kunal Mehta',
        scheduledAt: _at(0, hour: 16),
        status: ViewingStatus.confirmed,
      ),
      Viewing(
        id: 'v3',
        propertyId: 'p3',
        propertyTitle: '3 BHK rental · Shreeji Greens, Thaltej',
        clientName: 'Meena Joshi',
        agentName: 'Kunal Mehta',
        scheduledAt: _at(-3, hour: 11),
        status: ViewingStatus.requested,
      ),
      Viewing(
        id: 'v4',
        propertyId: 'p2',
        propertyTitle: '2 BHK · Sunrise Enclave, Bopal',
        clientName: 'S. Patel',
        agentName: 'Kunal Mehta',
        scheduledAt: _at(1, hour: 12),
        status: ViewingStatus.completed,
      ),
    ];

List<Deal> seedDeals() => [
      Deal(
        id: 'd1',
        propertyId: 'p1',
        propertyTitle: '3 BHK · Green Meadows, Bodakdev',
        buyerName: 'Rahul Mehta',
        sellerName: 'Owner — Green Meadows',
        agentName: 'Kunal Mehta',
        stage: DealStage.agreement,
        agreedPrice: 18000000,
        commissionRatePct: 1.0,
        openedAt: _at(20),
        offers: [
          Offer(
            id: 'd1o1',
            fromName: 'Rahul Mehta',
            fromAgent: false,
            amount: 17500000,
            status: OfferStatus.countered,
            at: _at(3),
            depth: 0,
          ),
          Offer(
            id: 'd1o2',
            fromName: 'Kunal Mehta (agent)',
            fromAgent: true,
            amount: 17800000,
            status: OfferStatus.accepted,
            at: _at(2),
            depth: 1,
          ),
          Offer(
            id: 'd1o3',
            fromName: 'Rahul Mehta',
            fromAgent: false,
            amount: 18000000,
            status: OfferStatus.pending,
            at: _at(1),
            depth: 2,
            expiresAt: _at(-3),
          ),
        ],
        events: [
          DealEvent(text: 'Stage → Agreement', at: _at(1)),
          DealEvent(text: 'Counter-offer Rs 1.80 Cr sent to buyer', at: _at(1)),
        ],
      ),
      Deal(
        id: 'd2',
        propertyId: 'p5',
        propertyTitle: '4 BHK Villa · Lakeview, Satellite',
        buyerName: 'Priya Nair',
        sellerName: 'Villas @ Satellite',
        agentName: 'Kunal Mehta',
        stage: DealStage.negotiation,
        commissionRatePct: 1.0,
        openedAt: _at(5),
        offers: [
          Offer(
            id: 'd2o1',
            fromName: 'Priya Nair',
            fromAgent: false,
            amount: 30500000,
            status: OfferStatus.pending,
            at: _at(2),
            depth: 0,
          ),
        ],
        events: [
          DealEvent(text: 'Stage → Negotiation', at: _at(2)),
        ],
      ),
      Deal(
        id: 'd3',
        propertyId: 'p8',
        propertyTitle: '3 BHK · Grand Palazzo, Bopal',
        buyerName: 'Arvind Bhatt',
        sellerName: 'Grand Palazzo owners',
        agentName: 'Kunal Mehta',
        stage: DealStage.offer,
        commissionRatePct: 1.0,
        openedAt: _at(2),
        offers: [
          Offer(
            id: 'd3o1',
            fromName: 'Arvind Bhatt',
            fromAgent: false,
            amount: 9200000,
            status: OfferStatus.pending,
            at: _at(1),
            depth: 0,
          ),
        ],
        events: [],
      ),
      Deal(
        id: 'd4',
        propertyId: 'p2',
        propertyTitle: '2 BHK · Sunrise Enclave, Bopal',
        buyerName: 'S. Patel',
        sellerName: 'Owner — Bopal',
        agentName: 'Kunal Mehta',
        stage: DealStage.lead,
        commissionRatePct: 1.0,
        openedAt: _at(1),
        events: [],
      ),
      Deal(
        id: 'd5',
        propertyId: 'p10',
        propertyTitle: 'Shop · Maninagar',
        buyerName: 'Kiran Desai',
        sellerName: 'Maninagar traders',
        agentName: 'Kunal Mehta',
        stage: DealStage.closed,
        agreedPrice: 6400000,
        commissionRatePct: 1.0,
        commissionPaid: true,
        openedAt: _at(30),
        events: [
          DealEvent(text: 'Closed at Rs 64,00,000 · commission paid', at: _at(8)),
        ],
      ),
    ];

List<Conversation> seedConversations() => [
      Conversation(
        id: 'c1',
        counterpartName: 'Rahul Mehta',
        propertyId: 'p1',
        propertyTitle: '3 BHK · Green Meadows, Bodakdev',
        unreadCount: 1,
        messages: [
          Message(
            id: 'c1m1',
            senderIsMe: false,
            senderName: 'Rahul Mehta',
            body: 'Hi, is the price negotiable?',
            at: _minsAgo(120),
          ),
          Message(
            id: 'c1m2',
            senderIsMe: true,
            senderName: 'You',
            body: 'Slightly — the owner is open to offers above Rs 1.8 Cr.',
            at: _minsAgo(110),
          ),
          Message(
            id: 'c1m3',
            senderIsMe: false,
            senderName: 'Rahul Mehta',
            body: 'Can I visit Saturday?',
            at: _minsAgo(2),
          ),
        ],
      ),
      Conversation(
        id: 'c2',
        counterpartName: 'Mehta Estates',
        messages: [
          Message(
            id: 'c2m1',
            senderIsMe: true,
            senderName: 'You',
            body: 'Agreement draft for the Bodakdev deal — please review.',
            at: _minsAgo(60),
          ),
          Message(
            id: 'c2m2',
            senderIsMe: false,
            senderName: 'Mehta Estates',
            body: "Received. I'll send it to the seller tonight.",
            at: _minsAgo(50),
          ),
        ],
      ),
      Conversation(
        id: 'c3',
        counterpartName: 'S. Patel',
        propertyId: 'p2',
        propertyTitle: '2 BHK · Sunrise Enclave, Bopal',
        unreadCount: 2,
        messages: [
          Message(
            id: 'c3m1',
            senderIsMe: false,
            senderName: 'S. Patel',
            body: 'Sharing the deed copy tomorrow',
            at: _minsAgo(180),
          ),
          Message(
            id: 'c3m2',
            senderIsMe: false,
            senderName: 'S. Patel',
            body: 'Also — is the parking covered?',
            at: _minsAgo(150),
          ),
        ],
      ),
      Conversation(
        id: 'c4',
        counterpartName: 'Owner — Grand Palazzo',
        propertyId: 'p8',
        propertyTitle: '3 BHK · Grand Palazzo, Bopal',
        messages: [
          Message(
            id: 'c4m1',
            senderIsMe: false,
            senderName: 'Owner — Grand Palazzo',
            body: 'Owner will be available Sunday 10–12 for visits.',
            at: _at(1, hour: 9),
          ),
        ],
      ),
    ];

List<AppNotification> seedNotifications() => [
      AppNotification(
        id: 'n1',
        type: NotificationType.lead,
        title: 'New lead: Rahul Mehta',
        body: '3 BHK · Green Meadows, Bodakdev',
        at: _minsAgo(2),
        route: '/agent/leads/l1',
      ),
      AppNotification(
        id: 'n2',
        type: NotificationType.message,
        title: 'Rahul Mehta: "Can I visit Saturday?"',
        body: '3 BHK · Green Meadows, Bodakdev',
        at: _minsAgo(2),
        route: '/chats/c1',
      ),
      AppNotification(
        id: 'n3',
        type: NotificationType.viewing,
        title: 'Viewing pending confirmation',
        body: 'Sat 11:00 AM · 3 BHK, Shreeji Greens, Thaltej',
        at: _at(0, hour: 7),
        route: '/agent/calendar',
      ),
      AppNotification(
        id: 'n4',
        type: NotificationType.deal,
        title: 'Offer accepted · Rs 1.80 Cr',
        body: 'Deal: 3 BHK Green Meadows, Bodakdev',
        at: _at(1, hour: 18),
        read: true,
        route: '/agent/deals/d1',
      ),
      AppNotification(
        id: 'n5',
        type: NotificationType.alert,
        title: '3 new matches: "3 BHK < Rs 2 Cr, Bodakdev"',
        body: 'Your saved search found new homes',
        at: _at(1, hour: 9),
        read: true,
        route: '/saved',
      ),
      AppNotification(
        id: 'n6',
        type: NotificationType.alert,
        title: 'Price dropped: 2 BHK, Bopal',
        body: 'Rs 5 L less than last week',
        at: _at(2, hour: 11),
        read: true,
        route: '/search',
      ),
    ];

List<SavedSearch> seedSavedSearches() => [
      SavedSearch(
        id: 'ss1',
        name: '3 BHK < Rs 2 Cr, Bodakdev',
        notify: true,
        newMatches: 3,
        updatedAt: _minsAgo(120),
      ),
      SavedSearch(
        id: 'ss2',
        name: '2 BHK rent, Bopal < Rs 30k',
        notify: false,
        newMatches: 0,
        updatedAt: _at(1),
      ),
      SavedSearch(
        id: 'ss3',
        name: 'Villa < Rs 3.5 Cr, Satellite',
        notify: true,
        newMatches: 1,
        updatedAt: _at(3),
      ),
    ];

List<PendingListing> seedPendingListings() => [
      PendingListing(
        id: 'q1',
        title: '2 BHK · Chadodi',
        ownerName: 'P. Shah',
        priceLabel: 'Rs 62 L',
        submittedAt: _minsAgo(120),
        flags: const ['Price outlier?'],
      ),
      PendingListing(
        id: 'q2',
        title: '1 BHK · Maninagar',
        ownerName: 'N. Trivedi',
        priceLabel: 'Rs 38 L',
        submittedAt: _minsAgo(300),
        flags: const ['Duplicate image hash'],
      ),
      PendingListing(
        id: 'q3',
        title: '3 BHK · Ophan',
        ownerName: 'R. Bhatt',
        priceLabel: 'Rs 1.1 Cr',
        submittedAt: _minsAgo(480),
      ),
      PendingListing(
        id: 'q4',
        title: 'Villa · Satellite',
        ownerName: 'S. Joshi',
        priceLabel: 'Rs 3.2 Cr',
        submittedAt: _at(1, hour: 8),
        flags: const ['RERA ID missing'],
      ),
    ];

List<VerificationRequest> seedVerifications() => [
      VerificationRequest(
        id: 'vf1',
        agentName: 'K. Mehta',
        reraNo: 'GJ-AG-2021-000456',
        docName: 'license-kunal.pdf',
        submittedAt: _minsAgo(300),
      ),
      VerificationRequest(
        id: 'vf2',
        agentName: 'D. Patel',
        reraNo: 'GJ-AG-2020-008812',
        docName: 'rera-cert-dhaval.jpg',
        submittedAt: _at(1, hour: 10),
      ),
    ];

List<ReportItem> seedReports() => [
      ReportItem(
        id: 'rp1',
        targetLabel: 'Listing: 2 BHK · Ophan',
        reason: 'Misleading photos',
        reporter: 'user_8823',
      ),
      ReportItem(
        id: 'rp2',
        targetLabel: 'User: N. Trivedi',
        reason: 'Spam inquiries',
        reporter: 'Mehta Estates',
      ),
      ReportItem(
        id: 'rp3',
        targetLabel: 'Listing: Plot · Shela',
        reason: 'Duplicate listing',
        reporter: 'user_1102',
        status: 'dismissed',
      ),
    ];

List<DemoUserRow> seedUsers() => [
      DemoUserRow(id: 'u1', name: 'Rahul Mehta', phone: '98XXXXXXXX', roleLabel: 'Buyer'),
      DemoUserRow(id: 'u2', name: 'P. Shah', phone: '97XXXXXXXX', roleLabel: 'Owner'),
      DemoUserRow(id: 'u3', name: 'N. Trivedi', phone: '96XXXXXXXX', roleLabel: 'Owner'),
      DemoUserRow(id: 'u4', name: 'D. Patel', phone: '95XXXXXXXX', roleLabel: 'Agent'),
      DemoUserRow(
        id: 'u5',
        name: 'user_8823',
        phone: '94XXXXXXXX',
        roleLabel: 'Buyer (suspended)',
        active: false,
      ),
    ];
