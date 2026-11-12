/// Raster paths and 1× nine-slice rects for the Sticker Defter look.
library;

import 'package:flutter/painting.dart';

abstract final class StickerAssets {
  static const _p = 'assets/images';

  // Backgrounds
  static const bgPaper = '$_p/bg_paper.png';
  static const bgGridTile = '$_p/bg_grid_tile.png';
  static const bgSpiralTile = '$_p/bg_spiral_tile.png';
  static const bgResultWin = '$_p/bg_result_win.png';
  static const bgResultLose = '$_p/bg_result_lose.png';
  static const overlayRaysGold = '$_p/overlay_rays_gold.png';
  static const overlayRaysPink = '$_p/overlay_rays_pink.png';
  static const overlayConfettiWin = '$_p/overlay_confetti_win.png';
  static const overlayConfettiLose = '$_p/overlay_confetti_lose.png';
  static const overlayDim = '$_p/overlay_dim.png';
  static const burstGold = '$_p/burst_gold.png';
  static const burstWhite = '$_p/burst_white.png';

  // Brand / doodles
  static const logoHockeybro = '$_p/logo_hockeybro.png';
  static const tapeYellow = '$_p/tape_yellow.png';
  static const tapeWhite = '$_p/tape_white.png';
  static const doodleStar = '$_p/doodle_star.png';
  static const doodlePlus = '$_p/doodle_plus.png';
  static const doodleSwirl = '$_p/doodle_swirl.png';

  // Mascots
  static const mascotDuo = '$_p/mascot_duo.png';
  static const mascotDuoSm = '$_p/mascot_duo_sm.png';
  static const mascotRedTrophy = '$_p/mascot_red_trophy.png';
  static const mascotRedKick = '$_p/mascot_red_kick.png';
  static const mascotRedSad = '$_p/mascot_red_sad.png';
  static const mascotBlueBot = '$_p/mascot_blue_bot.png';
  static const mascotBluePoint = '$_p/mascot_blue_point.png';
  static const mascotBlueSad = '$_p/mascot_blue_sad.png';
  static const mascotBlueTrophy = '$_p/mascot_blue_trophy.png';

  // Buttons
  static const btnPillRed = '$_p/btn_pill_red.png';
  static const btnPillRedPressed = '$_p/btn_pill_red_pressed.png';
  static const btnPillBlue = '$_p/btn_pill_blue.png';
  static const btnPillBluePressed = '$_p/btn_pill_blue_pressed.png';
  static const btnPillGold = '$_p/btn_pill_gold.png';
  static const btnPillGoldPressed = '$_p/btn_pill_gold_pressed.png';
  static const btnPillCream = '$_p/btn_pill_cream.png';
  static const btnPillCreamPressed = '$_p/btn_pill_cream_pressed.png';
  static const btnPillWhite = '$_p/btn_pill_white.png';
  static const btnPillWhitePressed = '$_p/btn_pill_white_pressed.png';
  static const btnPillInk = '$_p/btn_pill_ink.png';
  static const btnPillInkPressed = '$_p/btn_pill_ink_pressed.png';
  static const btnPillSmCream = '$_p/btn_pill_sm_cream.png';
  static const btnPillSmCreamPressed = '$_p/btn_pill_sm_cream_pressed.png';
  static const btnPillSmRed = '$_p/btn_pill_sm_red.png';
  static const btnPillSmRedPressed = '$_p/btn_pill_sm_red_pressed.png';
  static const btnPillSmBlue = '$_p/btn_pill_sm_blue.png';
  static const btnPillSmBluePressed = '$_p/btn_pill_sm_blue_pressed.png';
  static const segSelected = '$_p/seg_selected.png';
  static const iconCircle = '$_p/icon_circle.png';
  static const btnBack = '$_p/btn_back.png';
  static const btnPause = '$_p/btn_pause.png';
  static const btnBringPuck = '$_p/btn_bring_puck.png';

  // Panels
  static const panelCard = '$_p/panel_card.png';
  static const panelRow = '$_p/panel_row.png';
  static const panelSticky = '$_p/panel_sticky.png';
  static const polaroidFrame = '$_p/polaroid_frame.png';
  static const polaroidWin = '$_p/polaroid_win.png';
  static const polaroidLose = '$_p/polaroid_lose.png';
  static const scoreBoxRed = '$_p/score_box_red.png';
  static const scoreBoxBlue = '$_p/score_box_blue.png';
  static const scoreChip = '$_p/score_chip.png';
  static const tagChip = '$_p/tag_chip.png';
  static const stepBadge1 = '$_p/step_badge_1.png';
  static const stepBadge2 = '$_p/step_badge_2.png';
  static const stepBadge3 = '$_p/step_badge_3.png';
  static const toggleOn = '$_p/toggle_on.png';
  static const toggleOff = '$_p/toggle_off.png';

  // Icons
  static const iconBack = '$_p/icon_back.png';
  static const iconPause = '$_p/icon_pause.png';
  static const iconPlay = '$_p/icon_play.png';
  static const iconReset = '$_p/icon_reset.png';
  static const iconHome = '$_p/icon_home.png';
  static const iconGear = '$_p/icon_gear.png';
  static const iconQuestion = '$_p/icon_question.png';
  static const iconShield = '$_p/icon_shield.png';
  static const iconInfo = '$_p/icon_info.png';
  static const iconChev = '$_p/icon_chev.png';
  static const iconRobot = '$_p/icon_robot.png';
  static const iconPeople = '$_p/icon_people.png';
  static const iconGlobe = '$_p/icon_globe.png';
  static const iconMusic = '$_p/icon_music.png';
  static const iconVibe = '$_p/icon_vibe.png';
  static const iconStar = '$_p/icon_star.png';
  static const iconCheck = '$_p/icon_check.png';

  // Match pieces
  static const rink = '$_p/rink.png';
  static const dotEmpty = '$_p/dot_empty.png';
  static const dotBlue = '$_p/dot_blue.png';
  static const dotRed = '$_p/dot_red.png';
  static const malletBlue = '$_p/mallet_blue.png';
  static const malletRed = '$_p/mallet_red.png';
  static const puck = '$_p/puck.png';
  static const puckTrail = '$_p/puck_trail.png';

  /// Large images worth decoding before first paint.
  static const precache = [
    bgPaper,
    bgSpiralTile,
    logoHockeybro,
    mascotDuo,
    mascotDuoSm,
    rink,
    malletBlue,
    malletRed,
    puck,
    puckTrail,
    btnPillRed,
    btnPillBlue,
    btnPillGold,
    btnPillCream,
    btnPillSmCream,
    panelSticky,
    polaroidWin,
    polaroidLose,
    bgResultWin,
    bgResultLose,
    overlayConfettiWin,
    burstGold,
    burstWhite,
  ];

  // Nine-slice (1× pixel coords)
  static final pillSlice = Rect.fromLTRB(37, 16, 289, 57);
  static final pillSmSlice = Rect.fromLTRB(27, 12, 126, 41);
  static final segSlice = Rect.fromLTRB(19, 9, 87, 30);
  static final panelCardSlice = Rect.fromLTRB(18, 35, 308, 131);
  static final panelRowSlice = Rect.fromLTRB(16, 11, 310, 38);
  static final scoreChipSlice = Rect.fromLTRB(12, 12, 32.666666666666664, 40.666666666666664);
  static final tagChipSlice = Rect.fromLTRB(13, 7, 83, 19);

  static const pillPad = EdgeInsets.fromLTRB(3, 3, 3, 7);
  static const pillPressedPad = EdgeInsets.fromLTRB(3, 3, 3, 5);
  static const pillSmPad = EdgeInsets.fromLTRB(3, 3, 3, 7);
  static const pillSmPressedPad = EdgeInsets.fromLTRB(3, 3, 3, 5);

  /// Visual sprite scale vs physics radius (Mustafa).
  static const malletVisual = 1.3;
  static const puckVisual = 1.5;
}
