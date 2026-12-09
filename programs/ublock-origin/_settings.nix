{
  filterLists = [
    "user-filters"
    "ublock-filters"
    "ublock-badware"
    "ublock-privacy"
    "ublock-unbreak"
    "ublock-quick-fixes"
    "easylist"
    "adguard-generic"
    "adguard-mobile"
    "easyprivacy"
    "adguard-spyware-url"
    "block-lan"
    "urlhaus-1"
    "plowe-0"
    "dpollock-0"
    "adguard-cookies"
    "ublock-cookies-adguard"
    "fanboy-cookiemonster"
    "ublock-cookies-easylist"
    "adguard-social"
    "fanboy-social"
    "fanboy-thirdparty_social"
    "adguard-popup-overlays"
    "adguard-mobile-app-banners"
    "adguard-other-annoyances"
    "adguard-widgets"
    "easylist-annoyances"
    "easylist-chat"
    "easylist-newsletters"
    "easylist-notifications"
    "ublock-annoyances"
    "fanboy-ai-suggestions"
    "RUS-0"
  ];

  userFilters = {
    sites = {
      "aistudio.google.com" = [
        "##.ng-star-inserted.add-media-button"
        "##.search-entry-container-description"
        "##.search-entry-container-title"
        "##.ng-star-inserted.chat-hallucinations-disclaimer"
        "##.ng-star-inserted.banner-container"
        "##.ng-star-inserted.promo-card-wrapper"
        "##.upgrade-card-wrapper"
        "##ms-upgrade-options-callout.ng-star-inserted"
      ];
      "deepwiki.com" = [
        "##.md\\:right-0.md\\:left-0.md\\:bottom-4.mt-2.right-2.left-2.bottom-2.fixed.pointer-events-none"
      ];
      "gemini.google.com" = [
        "##.announcement-banner-container"
        "##.ng-star-inserted.ng-trigger-jumpstarterEntryAnimation.ng-trigger.ng-tns-c4093191533-9.jumpstarter"
      ];
      "github.com" = [
        "##html:style(--fontStack-sansSerif: \"Inter\", -apple-system, BlinkMacSystemFont, \"Segoe UI\", Helvetica, Arial, sans-serif !important;)"
        "##html:style(--fontStack-monospace: \"CommitMono Nerd Font\", \"CommitMono\", monospace !important; --font-monospace: \"CommitMono Nerd Font\", \"CommitMono\", monospace !important;)"
      ];
      "letterboxd.com" = [
        "##.js-hide-in-app.banner-950.banner"
        "##.film-news.section-margin"
      ];
      "listenbrainz.org" = [
        "###brainz-player"
        "##.volume"
      ];
      "mail.yandex.com" = [
        "##[class*=\"MultistepSidebarCarousel\"]"
      ];
      "market.yandex.ru" = [
        "##[id*=\"content/header\"][id*=\"madvHeaderPromo\"]"
      ];
      "minerstat.com" = [
        "##.playTotemancer"
      ];
      "musicbrainz.org" = [
        "##.c.rating"
      ];
      "news.ycombinator.com" = [
        "###hnmain:style(width: 30% !important; min-width: 400px !important)"
      ];
      "peel.fandom.com" = [
        "##.page__right-rail"
      ];
      "photopea.com" = [
        "##+js(set-constant, ___osw, undefined)"
        "##.app > div[style^=\"padding: 10px\"][style*=\"overflow: hidden; z-index:\"]:has(> a + img)"
        "##div[style^=\"padding-top: 10px; overflow: hidden; padding-left:\"] > img"
        "##div[style^=\"padding-top: 10px; overflow: hidden; padding-left:\"] > a[target=\"_blank\"] > img"
      ];
      "rutracker.org" = [
        "##div.bn-idx:nth-of-type(1)"
        "##div.bn-idx:nth-of-type(3)"
        "###sidebar1_wrap > .ext-links.bn-idx"
        "###idx-sidebar2 > .ext-links.bn-idx"
        "###idx-sidebar2 > div"
        "##.avatar"
        "##.nick-author.nick"
        "##.poster-flag"
        "##.nick"
        "##.post-time"
        "##.rank_img"
        "##.sig-body"
        "##.post_btn_2"
        "###thx-block > .sp-wrap"
        "###thx-btn-div"
        "###latest_news > .w100 > tbody > tr"
      ];
      "vault.bitwarden.com" = [
        "###premium-banner"
      ];
      "vk.com" = [
        "##.ConvoListFilter"
        "##.left_menu_nav_wrap"
        "##.LegalRecommendationsLinkLeftMenuAuthorized"
        "##.WideSeparator--legalRecommendationsLink.WideSeparator"
        "###businessNotify"
        "###friends_right_blocks_root > .vkui__root"
        "##.apps_feedRightAppsBlock__row"
        "##.apps_feedRightAppsBlock_single_app--.apps_feedRightAppsBlock_single_app.apps_feedRightAppsBlock.page_block"
      ];
      "www.goodreads.com" = [
        "##.uitext.smallText.greyText > .minirating"
        "##.uitext.smallText"
        "##.wtrRating.ratingStars"
      ];
      "www.kimi.com" = [
        "##.show-case-container"
        "##.case-list"
      ];
      "www.photopea.com" = [
        "##button.fitem:nth-of-type(7)"
        "##button.fitem:nth-of-type(8)"
        "##button.fitem:nth-of-type(6)"
        "##.confirm.window"
      ];
      "www.youtube.com" = [
        "##.sponsorBlockCategoryPill"
        "###secondary"
        "##ytd-rich-section-renderer.ytd-rich-grid-renderer.style-scope:nth-of-type(1)"
        "##ytd-rich-section-renderer.ytd-rich-grid-renderer.style-scope:nth-of-type(2)"
        "##grid-shelf-view-model.ytd-item-section-renderer.ytGridShelfViewModelHost"
        "##ytd-rich-section-renderer.ytd-rich-grid-renderer.style-scope:nth-of-type(3)"
        "##ytd-rich-section-renderer.ytd-rich-grid-renderer.style-scope:nth-of-type(4)"
        "###comments"
      ];
    };

    raw = ''
      @@||photopea.com/promo/no_ads.png

      ! rules turned off, kept as a record
      !aistudio.google.com##.ng-star-inserted.two-row-by-two-col-layout.ng-trigger-fadeInOut.ng-trigger.ng-tns-c2952524442-5.promo-gallery
      !aistudio.google.com##.ng-star-inserted.two-row-by-two-col-layout.ng-trigger-fadeInOut.ng-trigger.ng-tns-c3449494382-6.promo-gallery
      !aistudio.google.com##.promo-gallery-container
      !www.youtube.com##.ytd-app.style-scope.with-chipbar
      !www.youtube.com##ytd-mini-guide-entry-renderer.ytd-mini-guide-renderer.style-scope:nth-of-type(2)
      !www.youtube.com##ytd-guide-section-renderer.ytd-guide-renderer.style-scope:nth-of-type(3)
      !www.youtube.com##.ytp-fullscreen-grid-stills-container
      !www.youtube.com###expandable-metadata > .ytd-watch-flexy.style-scope
      !www.youtube.com##.ytd-watch-flexy.style-scope > .ytd-expandable-metadata-renderer.style-scope
      !www.youtube.com###flexible-item-buttons > yt-button-view-model.ytd-menu-renderer
      ! aistudio.google.com##.token-count-container
      !www.youtube.com###related
      !www.youtube.com###description-inline-expander > .ytd-watch-metadata.style-scope
      !www.youtube.com##.ytd-app.style-scope.with-chipbar
      !www.youtube.com###buttons > ytd-button-renderer.ytd-masthead.style-scope
    '';
  };

  adminSettings = {
    userSettings = {
      webrtcIPAddressHidden = true;
      userFiltersTrusted = true;
    };
  };
}
