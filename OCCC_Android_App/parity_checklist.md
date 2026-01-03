# OCCC iOS to Android Parity Checklist

Legend: OK = parity, PARTIAL = behavior differs, MISSING = not implemented

## Tabs and Primary Navigation
- Home tab: iOS TabView -> Android BottomNav (Screen.Home) [OK]
- Map tab: iOS TabView -> Android BottomNav (Screen.Map) [OK]
- Events tab: iOS TabView -> Android BottomNav (Screen.Events) [OK]
- Services tab: iOS TabView -> Android BottomNav (Screen.Services) [OK]
- More tab: iOS TabView -> Android BottomNav (Screen.More) [OK]

## Home Header and Top Actions
- OCCC logo opens https://www.occc.net: iOS logo tap -> Android globe button (website) [OK, placement differs]
- Language picker: iOS top-bar globe -> Android Language Settings in More (no Home shortcut) [PARTIAL]
- Call OCCC main line (407-685-9800): iOS top-bar phone -> Android top-bar phone [OK]
- Notifications: iOS top-bar bell -> Android top-bar bell (Notifications screen) [OK]
- Sunny chat card: iOS hero button -> Android SunnyGuideCard (Chat screen) [OK]

## Home (Attendee)
- Quick Action: Map -> Android Map tab [OK]
- Quick Action: Events -> Android Events tab [OK]
- Quick Action: Parking -> Android Parking detail [OK]
- Quick Action: Dining -> Android Dining detail [OK]
- Today at OCCC: Featured Event -> Android event detail [OK]
- Today at OCCC: Notifications -> Android Notifications [OK]
- Quick Access: Getting Here -> Android Transportation detail [OK]
- Quick Access: Parking -> Android Parking detail [OK]
- Quick Access: Campus Map -> Android Map tab [OK]
- Quick Access: Dining -> Android Dining detail [OK]
- Quick Access: District Navigator (https://www.occc.net/navigator) -> Android external link [OK]
- Quick Access: Event Calendar (https://events.occc.net) -> Android external link [OK]
- Amenities: Free Wi-Fi -> Android Wi-Fi detail [OK]
- Amenities: Cashless Venue -> Android Business Services detail [OK]
- Amenities: First Aid -> Android Safety detail [OK]
- Amenities: Accessibility -> Android Accessibility detail [OK]
- Amenities: ATMs -> Android Business Services detail [OK]
- Amenities: Sustainability (https://www.occc.net/About-Us/Sustainability) -> Android external link [OK]
- Amenities: Visit Orlando (https://www.visitorlando.com) -> Android external link [OK]

## Home (Planner)
- Event Planning Guide -> https://www.occc.net/Planner/Plan-Your-Event [OK]
- Interactive Floor Plans -> Map tab [OK]
- Request for Proposal -> https://www.occc.net/Planner/Book-an-Event [OK]
- Chapin Theater -> https://www.occc.net/Planner/Chapin-Theater [OK]
- Rigging Guidelines -> https://www.occc.net/Planner/Rigging-Guidelines [OK]
- Marketing Toolbox -> https://www.occc.net/About-Us/Marketing-Toolbox [OK]
- Service Partners: Food and Beverage -> https://www.occc.net/Planner/Service-Partners/Food-Beverage [OK]
- Service Partners: Audio-Visual -> https://www.occc.net/Planner/Service-Partners/Audio-Visual [OK]
- Service Partners: Shipping and Print -> https://www.occc.net/Planner/Service-Partners/Shipping-Print [OK]
- Service Partners: Wi-Fi and Internet -> https://www.occc.net/Planner/Service-Partners/Wi-Fi-Internet [OK]
- Service Partners: Digital Signage -> https://www.occc.net/Planner/Service-Partners/Digital-Signage [OK]
- Service Partners: Sustainability -> https://www.occc.net/Planner/Plan-Your-Event/Sustainability [OK]
- Contact Sales: call 800-345-9845 and email sales@occc.net -> Android buttons [OK]

## Home (Exhibitor)
- Exclusive Services (Electricity/Rigging/Water/Gas/Compressed Air/Cable TV) -> https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging [OK]
- Online Ordering Portal -> https://occc.ungerboeck.net/prod/app85.cshtml?AppCode=COE&CC=3&OrgCode=10 [OK]
- Utility Orders -> https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging [OK]
- Aerial Rigging -> https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging [OK]
- Shipping and Print -> https://www.occc.net/Exhibitor/Service-Partners/Shipping-Print [OK]
- Wi-Fi and Internet -> https://www.occc.net/Exhibitor/Service-Partners/Wi-Fi-Internet [OK]
- Exhibitor Guidelines -> https://www.occc.net/Exhibitor/Guidelines-Information [OK]
- Food and Beverage -> https://www.occc.net/Exhibitor/Service-Partners/Food-Beverage [OK]
- Digital Signage -> https://www.occc.net/Exhibitor/Service-Partners/Digital-Signage [OK]
- A/V Services -> https://www.occc.net/Exhibitor/Service-Partners/Audio-Visual [OK]
- Exhibitor Contact: call 407-685-9824 and email Exhibit.Services@occc.net [OK]
- Exhibitor Live Chat -> https://hostedusa6.whoson.com/newchat/chat.aspx?domain=occc.ungerboeck.com [OK]

## Map and POI
- Interactive Map (Concept3D) -> Android interactive map toggle [OK]
- Floor Plans -> Android native floor plans [OK]
- POI detail sheet -> Android POI detail screen [OK]
- POI favorite toggle -> Android missing [MISSING]
- Indoor/AR navigation (iOS ARNavigationView) -> Android missing [MISSING]

## Events
- Event detail Navigate -> Android opens maps with location [OK]
- Event detail Visit Website -> Android opens website [OK]
- Add to Calendar (Google/Outlook/Other) -> Android calendar buttons [OK]
- Share event -> Android share intent [OK]
- Schedule star toggle -> Android schedule toggle [OK]

## Services
- Parking: View parking details -> https://www.occc.net/parking [OK]
- Parking: Call (407-685-5825) / Email Parking@occc.net [OK]
- Dining: OCCC amenities link -> https://www.occc.net/Attendee/Amenities [OK]
- Dining: View Full Menus and Hours -> Publitas portfolio [OK]
- Dining: View Dining Portfolio -> Publitas portfolio [OK]
- Dining: Event Catering -> https://www.occc.net/Planner/Service-Partners/Food-Beverage [OK]
- Dining: Call OCCC (407-685-9800) / View Online [OK]
- Transportation: Uber/Lyft app links -> Android Play Store links [OK]
- Business Services: FedEx Office link -> https://www.fedex.com/en-us/office.html [OK]
- Accessibility: Scootaround call (1-888-441-7575) [OK]
- Safety: Call OCCC Security (407-685-1119) [OK]
- Wi-Fi info -> Android Wi-Fi screen [OK]

## More, Contact, Info
- Account -> Android Account screen [PARTIAL - sign-in gated by AUTH_ENABLED]
- Favorites -> Android Favorites screen [OK]
- Schedule -> Android Schedule screen [OK]
- About -> Android About screen [OK]
- Contact Us: main/toll-free/email -> Android Contact screen [OK]
- Social Media (Facebook/Instagram/X/LinkedIn) -> Android Contact screen [OK]
- FAQ -> Android FAQ screen [OK]
- Sustainability -> Android Sustainability screen (plus external link and email) [OK]
- Report an Issue -> Android Report Issue screen (gated by REPORTS_ENABLED) [OK]
- Notification Settings / Map Settings / Language / Accessibility -> Android settings screens [OK]

## Scanner and Deep Links
- QR scan: open http(s) URL -> Android opens URL [OK]
- QR scan: event/location deep link parsing -> Android missing [MISSING]
- Deep link: event/{id} -> Android deep link supported [OK]
- Deep link: parking/dining -> Android deep link supported [OK]
- Deep link: map/poi -> Android missing [MISSING]

## Other iOS-only Features
- Live Activities -> Android missing [MISSING]
- iOS Live Translation UI -> Android has Language Settings (no live-translation parity) [PARTIAL]

## Document Change Log
| Date | Change | Reason |
|------|--------|--------|
| 2025-12-30 | Added Report an Issue parity entry | Reflect new reports flow |
| 2025-12-29 | Noted Android sign-in gating in parity status | Reflect auth rollout control |
| 2025-12-29 | Reviewed for auth gating and Android lint fixes | Align documentation with latest code state |
