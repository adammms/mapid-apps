import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:mapid_apps/core/theme/app_colors.dart';

/// Ikon SVG yang disalin persis dari prototype. `{c}` diganti dengan warna.
enum AppIcons {
  dots(
      '<svg viewBox="0 0 24 24" fill="{c}"><circle cx="5" cy="12" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="19" cy="12" r="2"/></svg>'),
  mood(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.5" stroke-linecap="round"><path d="M21 12a9 9 0 1 0-9 9"/><path d="M8.5 14.5s1.2 1.6 3.5 1.6 3.5-1.6 3.5-1.6"/><circle cx="9" cy="9.5" r=".6" fill="{c}"/><circle cx="15" cy="9.5" r=".6" fill="{c}"/><path d="M18.5 15.5v5M16 18h5"/></svg>'),
  comment(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linejoin="round"><path d="M12 21a9 9 0 1 0-7.9-4.7L3 21l4.7-1.1A9 9 0 0 0 12 21Z"/></svg>'),
  share(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6"><circle cx="18" cy="5.5" r="2.7"/><circle cx="6" cy="12" r="2.7"/><circle cx="18" cy="18.5" r="2.7"/><path d="m8.4 13.3 7.2 3.9M15.6 6.8l-7.2 3.9"/></svg>'),
  lock(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linecap="round"><path d="M7 10V7.5a5 5 0 0 1 10 0V10"/><rect x="3.5" y="10" width="17" height="11" rx="4"/><path d="M12 14.5v2.5"/></svg>'),
  search(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round"><circle cx="11.5" cy="11.5" r="8.5"/><path d="m22 22-3.5-3.5"/></svg>'),
  bell(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6" stroke-linecap="round"><path d="M12 3a6 6 0 0 0-6 6v2.9c0 .6-.3 1.6-.6 2.1l-1.1 1.9c-.8 1.2-.2 2.6 1.1 3a20 20 0 0 0 13.2 0 2 2 0 0 0 1-3l-1.1-1.9c-.3-.5-.5-1.5-.5-2.1V9a6 6 0 0 0-6-6Z"/><path d="M15 19.5a3 3 0 0 1-6 0"/></svg>'),
  chevronDown(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="m5 9 7 7 7-7"/></svg>'),
  copy(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linejoin="round"><rect x="8" y="8" width="13" height="13" rx="3"/><path d="M16 8V6a3 3 0 0 0-3-3H6a3 3 0 0 0-3 3v7a3 3 0 0 0 3 3h2"/></svg>'),
  check(
      '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10" fill="{c}"/><path d="m7.5 12.3 3 3 6-6.3" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>'),
  send(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M12 19V5M5 12l7-7 7 7"/></svg>'),
  smile(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="3" y="3" width="18" height="18" rx="6"/><path d="M8.5 14s1.2 1.5 3.5 1.5 3.5-1.5 3.5-1.5"/><path d="M9 9.5h.01M15 9.5h.01"/></svg>'),
  moodSmall(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round"><path d="M21 12a9 9 0 1 0-9 9"/><path d="M8.5 14.5s1.2 1.6 3.5 1.6 3.5-1.6 3.5-1.6"/><path d="M18.5 15.5v5M16 18h5"/></svg>'),
  phone(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6" stroke-linejoin="round"><path d="M21.9 18.3c0 .4-.1.7-.2 1.1-.2.3-.4.7-.6 1-.5.5-1 .9-1.5 1.1-.6.2-1.2.4-1.8.4-.9 0-1.9-.2-2.9-.7a17 17 0 0 1-3.1-1.8 26 26 0 0 1-3-2.5 26 26 0 0 1-2.5-3 16 16 0 0 1-1.8-3.1C4 9.8 3.8 8.8 3.8 7.9c0-.6.1-1.2.3-1.7.2-.6.6-1.1 1-1.5.6-.6 1.2-.8 1.8-.8.2 0 .5 0 .7.1.2.1.4.3.6.5l2.3 3.3c.2.2.3.5.4.7l.1.6c0 .3-.1.5-.2.7l-.6.8-.8.8a.6.6 0 0 0-.2.4v.3l.1.3c.2.4.6.9 1 1.5.5.6 1 1.1 1.6 1.7l1.7 1.5c.5.4 1 .8 1.5 1h.3c.2 0 .3 0 .4-.2l.8-.8.8-.6c.2-.1.5-.2.7-.2l.6.1.7.4 3.3 2.3c.3.2.4.4.5.6.1.3.2.5.2.8Z"/></svg>'),
  mail(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6" stroke-linejoin="round"><rect x="2.5" y="4" width="19" height="16" rx="4"/><path d="m7 9 3.6 2.8c.8.6 2 .6 2.8 0L17 9"/></svg>'),
  whatsapp(
      '<svg viewBox="0 0 24 24" fill="{c}"><path d="M12 2a10 10 0 0 0-8.6 15.1L2 22l5-1.3A10 10 0 1 0 12 2Zm5.4 14.1c-.2.6-1.3 1.2-1.8 1.3-.5.1-1 .1-3.3-.9-2.8-1.2-4.6-4.1-4.7-4.3-.1-.2-1.1-1.5-1.1-2.9s.7-2 1-2.3c.2-.3.5-.3.7-.3h.5c.2 0 .4 0 .6.5l.9 2c.1.2.1.4 0 .5l-.3.5-.4.5c-.1.1-.3.3-.1.6.2.3.8 1.3 1.7 2.1 1.2 1 2.1 1.4 2.4 1.5.3.1.5.1.7-.1l1-1.2c.2-.3.4-.2.7-.1l2 .9c.3.1.5.2.5.3.1.2.1.7-.1 1.3Z"/></svg>'),
  back(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="m15 19-7-7 7-7"/></svg>'),
  clear(
      '<svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="10" fill="{c}"/><path d="m8.5 8.5 7 7m0-7-7 7" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg>'),
  clock(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7.5V12l3 2"/></svg>'),
  calendar(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linecap="round"><rect x="3" y="5" width="18" height="16" rx="4"/><path d="M8 3v4M16 3v4M3 10h18"/></svg>'),
  arrowRight(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12h14M13 6l6 6-6 6"/></svg>'),
  users(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.4" stroke-linecap="round"><circle cx="9" cy="8" r="4"/><path d="M2 21c0-4 3-6 7-6s7 2 7 6M16 4a4 4 0 0 1 0 8M22 21c0-3-1.5-5-4-5.7"/></svg>'),
  flag(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.4" stroke-linecap="round"><path d="M5 22V4M5 4h11l-2 4 2 4H5"/></svg>'),
  chat(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.4" stroke-linejoin="round"><path d="M12 21a9 9 0 1 0-7.9-4.7L3 21l4.7-1.1A9 9 0 0 0 12 21Z"/></svg>'),
  money(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.4"><rect x="2" y="6" width="20" height="12" rx="3"/><circle cx="12" cy="12" r="2.5"/></svg>'),
  reply(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M9 14 4 9l5-5"/><path d="M4 9h10.5a5.5 5.5 0 0 1 0 11H11"/></svg>'),
  note(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.4" stroke-linecap="round"><rect x="4" y="4" width="16" height="16" rx="3"/><path d="M8 9h8M8 13h8M8 17h5"/></svg>'),
  // Maps
  layers(
      '<svg viewBox="0 0 24 24" fill="{c}"><path d="M12 3 2.5 8.2 12 13.5l9.5-5.3L12 3Z"/><path d="m4.4 11.6-1.9 1 9.5 5.4 9.5-5.4-1.9-1L12 15.9l-7.6-4.3Z" opacity=".9"/><path d="m4.4 15.4-1.9 1L12 21.8l9.5-5.4-1.9-1L12 19.7l-7.6-4.3Z" opacity=".75"/></svg>'),
  plus(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.6" stroke-linecap="round"><path d="M12 5v14M5 12h14"/></svg>'),
  gps('<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.9" stroke-linecap="round"><circle cx="12" cy="12" r="6.5"/><circle cx="12" cy="12" r="2.3" fill="{c}"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3"/></svg>'),
  sort(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round"><path d="M3 7h18M6 12h12M10 17h4"/></svg>'),
  closeCircle(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6" stroke-linecap="round"><circle cx="12" cy="12" r="10"/><path d="m9.2 9.2 5.6 5.6m0-5.6-5.6 5.6"/></svg>'),
  moreOutline(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6"><circle cx="5" cy="12" r="1.8"/><circle cx="12" cy="12" r="1.8"/><circle cx="19" cy="12" r="1.8"/></svg>'),
  eye('<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/></svg>'),
  pin('<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7"><path d="M12 21s7-6.1 7-11.5A7 7 0 0 0 5 9.5C5 14.9 12 21 12 21Z"/><circle cx="12" cy="9.5" r="2.5"/></svg>'),
  flagOutline(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linecap="round"><path d="M5 22V4M5 4h11l-2 4 2 4H5"/></svg>'),
  camera(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="13" r="4"/><path d="M3 8h4.500l1.200-2h6.600l1.200 2H21"/><circle cx="17.500" cy="5.800" r=".6" fill="{c}"/></svg>'),
  pushpin(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M9 3h6l-1 6 3 3H7l3-3z"/><path d="M12 12v9"/></svg>'),
  // Community & chat
  pinTilt(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6" stroke-linejoin="round" stroke-linecap="round"><path d="M14.5 3.5 20.5 9.5l-2 .8-3.6 3.6.3 3.6-1.7 1.7-3.7-3.7L5 20.3M10 15.5l-1.6-1.6M7.6 11.6l1.7-1.7 3.6.3 3.6-3.6.8-2Z"/></svg>'),
  pinSolid(
      '<svg viewBox="0 0 24 24" fill="{c}"><path d="M14.5 3.5 20.5 9.5l-2 .8-3.6 3.6.3 3.6-1.7 1.7-9.1-9.1 1.7-1.7 3.6.3 3.6-3.6.8-2Z"/><path d="m4 20 4.6-4.6" stroke="{c}" stroke-width="2" stroke-linecap="round"/></svg>'),
  chats(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round"><path d="M17.5 10.5a7 7 0 1 0-12.9 3.8L3.5 18l3.9-1.1a7 7 0 0 0 10.1-6.4Z"/><path d="M20.4 13.6a6 6 0 0 1-1.1 5.7l.9 2.7-2.9-.9a6 6 0 0 1-6.2.1"/></svg>'),
  chevronRight(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="m9 5 7 7-7 7"/></svg>'),
  image(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="9" cy="9" r="2"/><path d="m3.5 17 5-5 4 4 2.5-2.5L21 19"/></svg>'),
  mapFold(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linejoin="round"><path d="M2.5 7v13l6-3 7 3 6-3V4l-6 3-7-3-6 3Z"/><path d="M8.5 4v13M15.5 7v13"/></svg>'),
  upload(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M12 15V3M7.5 7.5 12 3l4.5 4.5"/><path d="M4 13v5a3 3 0 0 0 3 3h10a3 3 0 0 0 3-3v-5"/></svg>'),
  cameraSmall(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linejoin="round"><path d="M4 8h3l2-3h6l2 3h3v11H4Z"/><circle cx="12" cy="13" r="3.5"/></svg>'),
  lockSmall(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="4" y="10" width="16" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/></svg>'),
  mic('<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/></svg>'),
  closeSmall(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="m9.5 9.5 5 5m0-5-5 5"/></svg>'),
  barHome(
      '<svg viewBox="0 0 24 24"><path d="M3.5 10.2 12 3.5l8.5 6.7V19a2.5 2.5 0 0 1-2.5 2.5H6A2.5 2.5 0 0 1 3.5 19Z" fill="{c}" stroke="{c}" stroke-width="1.5" stroke-linejoin="round"/><path d="M12 15.5v3" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg>'),
  barMap(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linejoin="round"><path d="M3 6.5 8.5 4l7 2.5L21 4v13.5L15.5 20l-7-2.5L3 20Z"/><path d="M8.5 4v13.5M15.5 6.5V20"/></svg>'),
  barAdd(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round"><circle cx="12" cy="12" r="9.5"/><path d="M12 8v8M8 12h8"/></svg>'),
  barInsight(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="5"/><rect x="8" y="11" width="3" height="6" rx="1.5"/><rect x="13" y="7" width="3" height="10" rx="1.5"/></svg>'),
  barChat(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M8 18H7a4 4 0 0 1-4-4V7a4 4 0 0 1 4-4h10a4 4 0 0 1 4 4v7a4 4 0 0 1-4 4h-3l-2 2.5Z"/><path d="M8 8.5h8M8 12.5h5"/></svg>'),
  doubleCheck(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m2 12.5 4.5 4.5L15 8.5"/><path d="m10.5 16 1 1L20 8.5"/></svg>'),
  // Community bagian 2
  download(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M12 4v11M7.5 10.5 12 15l4.5-4.5"/><path d="M4 15v3a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-3"/></svg>'),
  directions(
      '<svg viewBox="0 0 24 24" fill="{c}"><path d="M21 3 3 10.5l7.5 2.5 2.5 7.5Z"/></svg>'),
  globe(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8"><circle cx="12" cy="12" r="9.5"/><path d="M2.5 12h19M12 2.5c2.6 2.8 3.9 6 3.9 9.5S14.6 18.7 12 21.5M12 2.5C9.4 5.3 8.1 8.5 8.1 12s1.3 6.7 3.9 9.5"/></svg>'),
  expand(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 4h6v6M10 20H4v-6M20 4l-7 7M4 20l7-7"/></svg>'),
  arrowLeft(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M19 12H5M11 6l-6 6 6 6"/></svg>'),
  link(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M10 14a4.5 4.5 0 0 0 6.4 0l3-3a4.5 4.5 0 0 0-6.4-6.4l-1 1"/><path d="M14 10a4.5 4.5 0 0 0-6.4 0l-3 3a4.5 4.5 0 0 0 6.4 6.4l1-1"/></svg>'),
  dotsVertical(
      '<svg viewBox="0 0 24 24" fill="{c}"><circle cx="12" cy="5" r="2"/><circle cx="12" cy="12" r="2"/><circle cx="12" cy="19" r="2"/></svg>'),
  bellSolid(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2"><path d="M12 3a6 6 0 0 0-6 6v3l-1.5 3h15L18 12V9a6 6 0 0 0-6-6ZM10 19a2 2 0 0 0 4 0"/></svg>'),
  draft(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round"><rect x="4" y="4" width="16" height="16" rx="4"/><path d="M8 10h8M8 14h5"/></svg>'),
  play(
      '<svg viewBox="0 0 24 24" fill="{c}"><path d="M8 5.5v13a1 1 0 0 0 1.5.9l10.4-6.5a1 1 0 0 0 0-1.8L9.5 4.6A1 1 0 0 0 8 5.5Z"/></svg>'),
  // Navbar
  navHome(
      '<svg viewBox="0 0 24 24" fill="{c}"><path d="M10.6 2.9a2.4 2.4 0 0 1 2.8 0l7.3 5.300a2.4 2.4 0 0 1 .9 2.700l-2.8 8.600a2.4 2.4 0 0 1-2.3 1.700H7.500a2.4 2.4 0 0 1-2.3-1.700L2.4 10.900a2.4 2.4 0 0 1 .9-2.700Z"/></svg>'),
  navMaps(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.5" stroke-linejoin="round"><path d="M3 6.5v13l6-2.5 6 2.5 6-2.500v-13L15 6.5 9 4z"/><path d="M9 4v13M15 6.500v13"/></svg>'),
  navCommunity(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.5" stroke-linecap="round"><circle cx="9" cy="7.5" r="3.5"/><path d="M2.5 20c0-3.6 2.9-6 6.5-6s6.5 2.4 6.5 6"/><path d="M15.5 4.300a3.5 3.5 0 0 1 0 6.400M18 14.300c2.1.8 3.5 2.9 3.5 5.7"/></svg>'),
  rocket(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M13.9 4.600C16.3 2.9 19.3 2.6 21 3c.4 1.7.1 4.7-1.6 7.100l-5.9 5.9-5.5-5.500z"/><path d="M8 10.5 5.1 9.900a.8.8 0 0 0-.7.2L2.6 12l4 .9M13.5 16l.6 2.900a.8.8 0 0 1-.2.7L12 21.400l-.9-4"/><circle cx="16" cy="8" r="1.6"/><path d="M6.5 17.5 3 21M8.5 19 6.3 21.200M5 15.500l-2.2 2.2"/></svg>'),
  calendarAdd(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linecap="round"><path d="M21 12V9a4 4 0 0 0-4-4H7a4 4 0 0 0-4 4v8a4 4 0 0 0 4 4h5"/><path d="M8 3v4M16 3v4M3 10h18"/><circle cx="18" cy="18" r="4"/><path d="M18 16.3v3.400M16.3 18h3.400"/></svg>'),
  fileText(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M14 3H8a4 4 0 0 0-4 4v10a4 4 0 0 0 4 4h8a4 4 0 0 0 4-4V9z"/><path d="M14 3v6h6M8.5 13h7M8.5 17h4"/></svg>'),
  qrCode(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.8" stroke-linecap="round"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><path d="M14 14h3v3M21 14v.01M14 21h.01M17.5 21H21v-3.500"/></svg>'),
  info(
      '<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="1.7" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 11v5.500"/><circle cx="12" cy="7.8" r=".6" fill="{c}"/></svg>'),
  ban('<svg viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="m5.6 5.6 12.8 12.8"/></svg>');

  const AppIcons(this.svg);
  final String svg;
}

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color = AppColors.ink,
  });

  final AppIcons icon;
  final double size;
  final Color color;

  static String _hex(Color c) {
    final v = c.toARGB32() & 0xFFFFFF;
    return '#${v.toRadixString(16).padLeft(6, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      icon.svg.replaceAll('{c}', _hex(color)),
      width: size,
      height: size,
    );
  }
}
