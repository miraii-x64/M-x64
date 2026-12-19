<!doctype html>
<html>

<head>
    <meta charset=utf8>
    <meta name=viewport content="width=device-width,initial-scale=1,viewport-fit=cover">
    <style>
        :root {
            color-scheme: light;
            box-sizing: border-box;
            padding-top: env(safe-area-inset-top, 0px);
            padding-bottom: env(safe-area-inset-bottom, 0px)
        }

        html {
            scroll-padding-top: env(safe-area-inset-top, 0px)
        }

        body {
            margin: 0;
            padding: 0;
            font: 14px -apple-system, BlinkMacSystemFont, sans-serif;
            background: #fff;
            color: #000
        }

        img {
            max-width: 100%
        }

        [hidden]:not([hidden=until-found i]) {
            display: none !important
        }
    </style>
</head>

<body>
    <title>M-x64 docs</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link rel="stylesheet"
        href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=JetBrains+Mono:wght@400;500&display=swap">
    <script src="https://unpkg.com/lucide@0.469.0/dist/umd/lucide.min.js"></script>
    <style>
        /* layout: 52px top bar, then 3 columns: 244px page tree | 1fr content (max 700) | 196px outline. Radius 8, hairlines, crimson only for active/focus. */
        :root {
            --bg: #09090b;
            --bg2: #0f0f12;
            --bg3: #17171b;
            --line: #1e1e23;
            --line2: #2b2b32;
            --fg: #ececef;
            --fg2: #b6b6be;
            --mut: #82828c;
            --accent: #e5405e;
            --soft: color-mix(in srgb, var(--accent) 13%, transparent);
            --k: #e8758c;
            --s: #9fcf8a;
            --n: #e3b36f;
            --c: #5f5f69;
            --fn: #8fb4e8;
            --warn: #e3b36f;
            --ok: #7fcf9a;
            --f: "Inter", system-ui, -apple-system, "Segoe UI", sans-serif;
            --m: "JetBrains Mono", ui-monospace, "SF Mono", Menlo, Consolas, monospace;
            --nav: 52px;
            color-scheme: dark;
        }

        :root[data-theme="light"] {
            --bg: #ffffff;
            --bg2: #f7f7f8;
            --bg3: #efeff1;
            --line: #ebebee;
            --line2: #dcdce1;
            --fg: #17171a;
            --fg2: #46464e;
            --mut: #70707a;
            --accent: #c42848;
            --k: #c42848;
            --s: #3d7a2c;
            --n: #96610f;
            --c: #9a9aa3;
            --fn: #2c62b3;
            --warn: #96610f;
            --ok: #2d7a49;
            color-scheme: light;
        }

        * {
            box-sizing: border-box;
        }

        html {
            scroll-padding-top: calc(var(--nav) + 16px);
        }

        body {
            margin: 0;
            background: var(--bg);
            color: var(--fg2);
            font: 400 14px/1.65 var(--f);
            -webkit-font-smoothing: antialiased;
        }

        body::before {
            content: "";
            position: fixed;
            inset: 0 0 auto;
            height: env(safe-area-inset-top, 0px);
            background: var(--bg);
            z-index: 60;
        }

        a {
            color: var(--fg);
            text-decoration: underline;
            text-decoration-color: var(--line2);
            text-underline-offset: 3px;
            transition: text-decoration-color .15s;
        }

        a:hover {
            text-decoration-color: var(--accent);
        }

        code,
        pre,
        kbd {
            font-family: var(--m);
        }

        button {
            font-family: inherit;
            color: inherit;
        }

        .i {
            width: 15px;
            height: 15px;
            stroke-width: 1.75;
            flex: none;
        }

        :focus-visible {
            outline: 2px solid var(--accent);
            outline-offset: 2px;
            border-radius: 4px;
        }

        /* top bar */
        .bar {
            position: sticky;
            top: env(safe-area-inset-top, 0px);
            z-index: 50;
            height: var(--nav);
            background: color-mix(in srgb, var(--bg) 88%, transparent);
            backdrop-filter: blur(10px);
            -webkit-backdrop-filter: blur(10px);
            border-bottom: 1px solid var(--line);
        }

        .bar-in {
            max-width: 1320px;
            height: 100%;
            margin: 0 auto;
            padding: 0 max(20px, env(safe-area-inset-right, 0px)) 0 max(20px, env(safe-area-inset-left, 0px));
            display: grid;
            grid-template-columns: 224px minmax(0, 1fr) auto;
            align-items: center;
            gap: 20px;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 9px;
            color: var(--fg);
            text-decoration: none;
            font-weight: 600;
            font-size: 14.5px;
            letter-spacing: -0.01em;
        }

        .logo i {
            display: grid;
            place-items: center;
            width: 22px;
            height: 22px;
            border-radius: 6px;
            background: var(--accent);
            color: #fff;
            font: 600 11px var(--m);
            font-style: normal;
        }

        .logo em {
            font: 400 11px var(--m);
            font-style: normal;
            color: var(--mut);
            padding: 1px 6px;
            border: 1px solid var(--line2);
            border-radius: 99px;
        }

        .sbtn {
            justify-self: center;
            width: min(100%, 420px);
            height: 34px;
            display: flex;
            align-items: center;
            gap: 9px;
            padding: 0 8px 0 11px;
            background: var(--bg2);
            border: 1px solid var(--line2);
            border-radius: 8px;
            color: var(--mut);
            font-size: 13px;
            cursor: pointer;
            transition: border-color .15s, background .15s;
        }

        .sbtn:hover {
            border-color: var(--mut);
        }

        .sbtn span {
            flex: 1;
            text-align: left;
        }

        .kbd {
            font: 500 10.5px var(--m);
            color: var(--mut);
            border: 1px solid var(--line2);
            border-radius: 4px;
            padding: 0 5px;
            line-height: 18px;
            background: var(--bg);
        }

        .acts {
            display: flex;
            gap: 2px;
            align-items: center;
        }

        .ib {
            display: grid;
            place-items: center;
            width: 32px;
            height: 32px;
            border: 0;
            background: transparent;
            color: var(--mut);
            border-radius: 7px;
            cursor: pointer;
            transition: background .15s, color .15s;
            text-decoration: none;
        }

        .ib:hover {
            background: var(--bg3);
            color: var(--fg);
        }

        .ib .i {
            width: 17px;
            height: 17px;
        }

        .menu {
            display: none;
        }

        /* frame */
        .frame {
            max-width: 1320px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: 244px minmax(0, 1fr) 196px;
            padding: 0 max(20px, env(safe-area-inset-right, 0px)) 0 max(0px, env(safe-area-inset-left, 0px));
        }

        .side {
            position: sticky;
            top: calc(var(--nav) + env(safe-area-inset-top, 0px));
            height: calc(100vh - var(--nav) - env(safe-area-inset-top, 0px));
            overflow-y: auto;
            padding: 22px 14px 40px 20px;
            scrollbar-width: thin;
            scrollbar-color: var(--line2) transparent;
        }

        .grp {
            margin: 0 0 20px;
        }

        .grp h6 {
            margin: 0 0 6px 10px;
            font: 600 11.5px var(--f);
            color: var(--fg);
            letter-spacing: 0;
        }

        .grp a {
            display: flex;
            align-items: center;
            gap: 9px;
            height: 30px;
            padding: 0 10px;
            color: var(--mut);
            text-decoration: none;
            font-size: 13.5px;
            border-radius: 7px;
            transition: background .15s, color .15s;
        }

        .grp a .i {
            width: 15px;
            height: 15px;
        }

        .grp a:hover {
            color: var(--fg);
            background: var(--bg3);
        }

        .grp a.on {
            color: var(--accent);
            background: var(--soft);
            font-weight: 500;
        }

        .doc {
            min-width: 0;
            padding: 34px 44px 90px;
        }

        .pg {
            display: none;
            max-width: 700px;
            margin: 0 auto 0 0;
        }

        .pg.on {
            display: block;
            animation: rise .28s cubic-bezier(.2, .7, .2, 1);
        }

        @keyframes rise {
            from {
                opacity: 0;
                transform: translateY(8px);
            }

            to {
                opacity: 1;
                transform: none;
            }
        }

        .eyebrow {
            margin: 0 0 6px;
            font: 600 12px var(--f);
            color: var(--accent);
        }

        h1 {
            margin: 0 0 8px;
            font: 600 28px/1.2 var(--f);
            color: var(--fg);
            letter-spacing: -0.025em;
        }

        .lead {
            margin: 0 0 26px;
            font-size: 15.5px;
            color: var(--mut);
            max-width: 60ch;
        }

        h2 {
            margin: 38px 0 10px;
            font: 600 18px/1.3 var(--f);
            color: var(--fg);
            letter-spacing: -0.015em;
        }

        h2:first-of-type {
            margin-top: 0;
        }

        h3 {
            margin: 24px 0 8px;
            font: 600 14px var(--f);
            color: var(--fg);
        }

        p {
            margin: 0 0 12px;
            max-width: 64ch;
        }

        ul {
            margin: 0 0 14px;
            padding-left: 18px;
            max-width: 64ch;
        }

        li {
            margin: 4px 0;
        }

        b {
            color: var(--fg);
            font-weight: 500;
        }

        :not(pre)>code {
            font-size: 12px;
            padding: 1.5px 5px;
            background: var(--bg3);
            border: 1px solid var(--line);
            border-radius: 5px;
            color: var(--fg);
        }

        kbd {
            font-size: 11px;
            padding: 0 5px;
            line-height: 18px;
            border: 1px solid var(--line2);
            border-radius: 4px;
            background: var(--bg2);
            color: var(--fg2);
        }

        /* code */
        .code {
            position: relative;
            margin: 0 0 18px;
            background: var(--bg2);
            border: 1px solid var(--line);
            border-radius: 10px;
            overflow: hidden;
        }

        .code .fn {
            display: flex;
            align-items: center;
            gap: 7px;
            height: 34px;
            padding: 0 14px;
            border-bottom: 1px solid var(--line);
            font: 400 12px var(--m);
            color: var(--mut);
        }

        .code pre {
            margin: 0;
            padding: 14px 16px;
            overflow-x: auto;
            font-size: 12.5px;
            line-height: 1.7;
            color: var(--fg2);
            tab-size: 2;
            scrollbar-width: thin;
            scrollbar-color: var(--line2) transparent;
        }

        .cp {
            position: absolute;
            top: 5px;
            right: 5px;
            display: inline-flex;
            align-items: center;
            gap: 5px;
            height: 26px;
            padding: 0 8px;
            background: var(--bg2);
            border: 1px solid var(--line2);
            color: var(--mut);
            border-radius: 6px;
            font: 500 11.5px var(--f);
            cursor: pointer;
            opacity: 0;
            transition: opacity .15s, color .15s, border-color .15s;
        }

        .code:hover .cp,
        .cp:focus-visible {
            opacity: 1;
        }

        .cp:hover {
            color: var(--fg);
            border-color: var(--mut);
        }

        .cp.ok {
            color: var(--ok);
            opacity: 1;
        }

        @media (hover: none) {
            .cp {
                opacity: 1;
            }
        }

        .k {
            color: var(--k);
        }

        .s {
            color: var(--s);
        }

        .n {
            color: var(--n);
        }

        .c {
            color: var(--c);
        }

        .fnc {
            color: var(--fn);
        }

        .cg {
            margin: 0 0 18px;
            border: 1px solid var(--line);
            border-radius: 10px;
            background: var(--bg2);
            overflow: hidden;
        }

        .cg .code {
            margin: 0;
            border: 0;
            border-radius: 0;
        }

        .cg-t {
            display: flex;
            gap: 2px;
            padding: 0 8px;
            border-bottom: 1px solid var(--line);
            overflow-x: auto;
        }

        .cg-t button {
            position: relative;
            height: 36px;
            padding: 0 10px;
            background: none;
            border: 0;
            color: var(--mut);
            font: 500 12.5px var(--f);
            cursor: pointer;
            white-space: nowrap;
            transition: color .15s;
        }

        .cg-t button:hover {
            color: var(--fg);
        }

        .cg-t button.on {
            color: var(--fg);
        }

        .cg-t button.on::after {
            content: "";
            position: absolute;
            left: 8px;
            right: 8px;
            bottom: -1px;
            height: 2px;
            background: var(--accent);
            border-radius: 2px;
        }

        .cg-p {
            display: none;
        }

        .cg-p.on {
            display: block;
            animation: fade .2s;
        }

        @keyframes fade {
            from {
                opacity: 0;
            }

            to {
                opacity: 1;
            }
        }

        /* parameters */
        .params {
            margin: 0 0 18px;
            border-top: 1px solid var(--line);
        }

        .pf {
            padding: 12px 0;
            border-bottom: 1px solid var(--line);
        }

        .pf-h {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 7px;
            margin-bottom: 3px;
        }

        .pn {
            font: 500 12.5px var(--m);
            color: var(--fg);
            padding: 1px 6px;
            background: var(--bg3);
            border-radius: 5px;
        }

        .ty {
            font: 400 11.5px var(--m);
            color: var(--mut);
        }

        .df {
            font: 400 11px var(--m);
            color: var(--mut);
            padding: 0 6px;
            border: 1px solid var(--line2);
            border-radius: 99px;
            line-height: 18px;
        }

        .rq {
            font: 500 11px var(--f);
            color: var(--accent);
            padding: 0 7px;
            background: var(--soft);
            border-radius: 99px;
            line-height: 18px;
        }

        .pf p {
            margin: 0;
            font-size: 13.5px;
        }

        /* callouts, cards, steps, accordion */
        .co {
            display: flex;
            gap: 11px;
            padding: 11px 14px;
            margin: 0 0 18px;
            border: 1px solid var(--line);
            border-radius: 10px;
            background: var(--bg2);
            font-size: 13.5px;
            max-width: 64ch;
        }

        .co .i {
            margin-top: 3px;
            width: 16px;
            height: 16px;
        }

        .co p {
            margin: 0;
            max-width: none;
        }

        .co.note .i {
            color: var(--fn);
        }

        .co.tip .i {
            color: var(--ok);
        }

        .co.warn .i {
            color: var(--warn);
        }

        .cards {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 10px;
            margin: 0 0 22px;
        }

        .card {
            display: block;
            padding: 14px;
            border: 1px solid var(--line);
            border-radius: 10px;
            background: var(--bg2);
            text-decoration: none;
            transition: border-color .15s, transform .15s, background .15s;
        }

        .card:hover {
            border-color: var(--line2);
            background: var(--bg3);
            transform: translateY(-1px);
        }

        .card .ci {
            display: grid;
            place-items: center;
            width: 30px;
            height: 30px;
            margin-bottom: 10px;
            border-radius: 8px;
            background: var(--soft);
            color: var(--accent);
        }

        .card b {
            display: block;
            font-size: 13.5px;
        }

        .card span {
            display: block;
            margin-top: 2px;
            font-size: 12.5px;
            color: var(--mut);
            line-height: 1.5;
        }

        .steps {
            position: relative;
            margin: 0 0 22px;
            padding-left: 38px;
            counter-reset: st;
        }

        .steps::before {
            content: "";
            position: absolute;
            left: 11px;
            top: 6px;
            bottom: 6px;
            width: 1px;
            background: var(--line2);
        }

        .st {
            position: relative;
            padding-bottom: 8px;
            counter-increment: st;
        }

        .st::before {
            content: counter(st);
            position: absolute;
            left: -38px;
            top: 0;
            width: 23px;
            height: 23px;
            display: grid;
            place-items: center;
            background: var(--bg);
            border: 1px solid var(--line2);
            border-radius: 99px;
            font: 500 11.5px var(--m);
            color: var(--fg);
        }

        .st h3 {
            margin: 0 0 6px;
            line-height: 23px;
        }

        .acc {
            margin: 0 0 18px;
            border: 1px solid var(--line);
            border-radius: 10px;
            overflow: hidden;
        }

        .acc details {
            border-bottom: 1px solid var(--line);
        }

        .acc details:last-child {
            border-bottom: 0;
        }

        .acc summary {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding: 11px 14px;
            cursor: pointer;
            list-style: none;
            color: var(--fg);
            font-weight: 500;
            font-size: 13.5px;
            transition: background .15s;
        }

        .acc summary::-webkit-details-marker {
            display: none;
        }

        .acc summary:hover {
            background: var(--bg2);
        }

        .acc summary .i {
            transition: transform .2s;
            color: var(--mut);
        }

        .acc details[open] summary .i {
            transform: rotate(180deg);
        }

        .acc .ab {
            padding: 0 14px 12px;
        }

        .acc .ab p {
            margin: 0;
        }

        .sw {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
            margin: 0 0 18px;
        }

        .sw div {
            display: flex;
            align-items: center;
            gap: 9px;
            padding: 7px 12px 7px 8px;
            background: var(--bg2);
            border: 1px solid var(--line);
            border-radius: 8px;
            font-size: 13px;
            color: var(--fg);
        }

        .sw span {
            display: inline-flex;
            border-radius: 4px;
            overflow: hidden;
        }

        .sw i {
            display: block;
            width: 11px;
            height: 18px;
        }

        /* generator */
        .gen {
            display: grid;
            grid-template-columns: 200px minmax(0, 1fr);
            gap: 14px;
            margin: 0 0 22px;
            align-items: start;
        }

        .gen .ctl {
            display: flex;
            flex-direction: column;
            gap: 12px;
            padding: 14px;
            border: 1px solid var(--line);
            border-radius: 10px;
            background: var(--bg2);
        }

        .gen label {
            display: flex;
            flex-direction: column;
            gap: 5px;
            font: 500 12px var(--f);
            color: var(--mut);
        }

        .gen input[type="text"],
        .gen select {
            height: 32px;
            padding: 0 9px;
            background: var(--bg);
            border: 1px solid var(--line2);
            border-radius: 7px;
            color: var(--fg);
            font: 400 13px var(--f);
            outline: none;
            width: 100%;
            transition: border-color .15s;
        }

        .gen input[type="text"]:focus,
        .gen select:focus {
            border-color: var(--accent);
        }

        .gen .ck {
            flex-direction: row;
            align-items: center;
            gap: 8px;
            color: var(--fg2);
            font-weight: 400;
            font-size: 13px;
            cursor: pointer;
        }

        .gen .ck input {
            accent-color: var(--accent);
            width: 15px;
            height: 15px;
            margin: 0;
        }

        .gen .code {
            margin: 0;
            min-width: 0;
        }

        .nxt {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 10px;
            margin-top: 44px;
            max-width: 700px;
        }

        .nxt a {
            display: flex;
            flex-direction: column;
            gap: 2px;
            padding: 12px 14px;
            border: 1px solid var(--line);
            border-radius: 10px;
            text-decoration: none;
            transition: border-color .15s, background .15s;
        }

        .nxt a:hover {
            border-color: var(--line2);
            background: var(--bg2);
        }

        .nxt a small {
            font: 400 11.5px var(--f);
            color: var(--mut);
        }

        .nxt a b {
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 13.5px;
        }

        .nxt a.r {
            text-align: right;
            align-items: flex-end;
            grid-column: 2;
        }

        .foot {
            margin-top: 28px;
            padding-top: 16px;
            border-top: 1px solid var(--line);
            font-size: 12.5px;
            color: var(--mut);
            max-width: 700px;
        }

        /* outline */
        .toc {
            position: sticky;
            top: calc(var(--nav) + env(safe-area-inset-top, 0px));
            height: calc(100vh - var(--nav) - env(safe-area-inset-top, 0px));
            padding: 36px 0 40px 8px;
            overflow-y: auto;
            scrollbar-width: none;
        }

        .toc h6 {
            display: flex;
            align-items: center;
            gap: 7px;
            margin: 0 0 10px;
            font: 600 12px var(--f);
            color: var(--fg);
        }

        .toc-l {
            position: relative;
            border-left: 1px solid var(--line);
        }

        .toc a {
            display: block;
            padding: 3px 0 3px 12px;
            margin-left: -1px;
            border-left: 1px solid transparent;
            font-size: 12.5px;
            line-height: 1.45;
            color: var(--mut);
            text-decoration: none;
            transition: color .15s, border-color .15s;
        }

        .toc a:hover {
            color: var(--fg);
        }

        .toc a.on {
            color: var(--accent);
            border-left-color: var(--accent);
        }

        /* palette */
        .pal {
            position: fixed;
            inset: 0;
            z-index: 80;
            display: none;
            align-items: flex-start;
            justify-content: center;
            padding: max(12vh, env(safe-area-inset-top, 0px)) 16px 16px;
            background: color-mix(in srgb, #000 55%, transparent);
            backdrop-filter: blur(3px);
            -webkit-backdrop-filter: blur(3px);
        }

        .pal.on {
            display: flex;
            animation: fade .15s;
        }

        .pal-b {
            width: min(560px, 100%);
            max-height: 70vh;
            display: flex;
            flex-direction: column;
            background: var(--bg);
            border: 1px solid var(--line2);
            border-radius: 12px;
            box-shadow: 0 24px 60px rgba(0, 0, 0, .45);
            overflow: hidden;
            animation: pop .18s cubic-bezier(.2, .8, .2, 1);
        }

        @keyframes pop {
            from {
                opacity: 0;
                transform: scale(.97) translateY(-6px);
            }

            to {
                opacity: 1;
                transform: none;
            }
        }

        .pal-i {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 0 14px;
            height: 48px;
            border-bottom: 1px solid var(--line);
            color: var(--mut);
        }

        .pal-i input {
            flex: 1;
            min-width: 0;
            height: 100%;
            background: none;
            border: 0;
            outline: none;
            color: var(--fg);
            font: 400 14.5px var(--f);
        }

        .pal-r {
            overflow-y: auto;
            padding: 6px;
        }

        .pal-r a {
            display: flex;
            align-items: center;
            gap: 11px;
            padding: 8px 10px;
            border-radius: 8px;
            text-decoration: none;
            color: var(--fg2);
            font-size: 13.5px;
        }

        .pal-r a.on {
            background: var(--soft);
            color: var(--fg);
        }

        .pal-r a .i {
            color: var(--mut);
        }

        .pal-r a.on .i {
            color: var(--accent);
        }

        .pal-r a small {
            margin-left: auto;
            font: 400 11.5px var(--f);
            color: var(--mut);
            white-space: nowrap;
        }

        .pal-e {
            padding: 26px 14px;
            text-align: center;
            color: var(--mut);
            font-size: 13px;
        }

        .pal-f {
            display: flex;
            gap: 14px;
            padding: 8px 14px;
            border-top: 1px solid var(--line);
            font-size: 11.5px;
            color: var(--mut);
        }

        .scrim {
            display: none;
        }

        @media (max-width: 1100px) {
            .frame {
                grid-template-columns: 244px minmax(0, 1fr);
            }

            .toc {
                display: none;
            }
        }

        @media (max-width: 800px) {
            .bar-in {
                grid-template-columns: auto minmax(0, 1fr) auto;
                gap: 8px;
                padding-left: max(16px, env(safe-area-inset-left, 0px));
                padding-right: max(10px, env(safe-area-inset-right, 0px));
            }

            .menu {
                display: grid;
            }

            .sbtn {
                width: 100%;
                max-width: none;
            }

            .sbtn .kbd {
                display: none;
            }

            .logo em {
                display: none;
            }

            .frame {
                grid-template-columns: minmax(0, 1fr);
                padding: 0;
            }

            .side {
                position: fixed;
                z-index: 70;
                top: 0;
                bottom: 0;
                left: 0;
                width: min(290px, 86vw);
                height: auto;
                padding: calc(24px + env(safe-area-inset-top, 0px)) 14px 40px max(20px, env(safe-area-inset-left, 0px));
                background: var(--bg);
                border-right: 1px solid var(--line2);
                transform: translateX(-102%);
                transition: transform .25s cubic-bezier(.2, .8, .2, 1);
            }

            .side.on {
                transform: none;
            }

            .scrim {
                position: fixed;
                inset: 0;
                z-index: 65;
                background: rgba(0, 0, 0, .5);
                opacity: 0;
                pointer-events: none;
                transition: opacity .2s;
                display: block;
            }

            .scrim.on {
                opacity: 1;
                pointer-events: auto;
            }

            .doc {
                padding: 26px max(16px, env(safe-area-inset-right, 0px)) 70px max(16px, env(safe-area-inset-left, 0px));
            }

            h1 {
                font-size: 24px;
            }

            .cards {
                grid-template-columns: minmax(0, 1fr);
            }

            .gen {
                grid-template-columns: minmax(0, 1fr);
            }

            .nxt {
                grid-template-columns: 1fr;
            }

            .nxt a.r {
                grid-column: 1;
            }
        }

        @media (prefers-reduced-motion: reduce) {
            * {
                animation: none !important;
                transition: none !important;
            }
        }
    </style>

    <header class="bar">
        <div class="bar-in">
            <a class="logo" href="#intro"><i>M</i>M-x64<em id="ver">v0.20.2</em></a>
            <button class="sbtn" id="open-s" type="button" aria-label="Search documentation"><i data-lucide="search"
                    class="i"></i><span>Search documentation</span><kbd class="kbd" id="sk">Ctrl K</kbd></button>
            <div class="acts">
                <a class="ib" href="https://github.com/miraii-x64/M-x64" target="_blank" rel="noopener"
                    aria-label="GitHub"><i data-lucide="github" class="i"></i></a>
                <button class="ib" id="theme" type="button" aria-label="Toggle theme"><i data-lucide="sun-moon"
                        class="i"></i></button>
                <button class="ib menu" id="menu" type="button" aria-label="Open menu"><i data-lucide="menu"
                        class="i"></i></button>
            </div>
        </div>
    </header>

    <div class="scrim" id="scrim"></div>
    <div class="frame">
        <aside class="side" id="side" aria-label="Pages">
            <div class="grp">
                <h6>Get started</h6>
                <a href="#intro" data-pg="intro"><i data-lucide="house" class="i"></i>Introduction</a>
                <a href="#quick-start" data-pg="quick-start"><i data-lucide="rocket" class="i"></i>Quick start</a>
            </div>
            <div class="grp">
                <h6>Guides</h6>
                <a href="#window" data-pg="window"><i data-lucide="app-window" class="i"></i>Window</a>
                <a href="#tabs" data-pg="tabs"><i data-lucide="panels-top-left" class="i"></i>Tabs</a>
                <a href="#loading" data-pg="loading"><i data-lucide="loader" class="i"></i>Loading states</a>
                <a href="#notifications" data-pg="notifications"><i data-lucide="bell" class="i"></i>Notifications</a>
                <a href="#key-system" data-pg="key-system"><i data-lucide="key-round" class="i"></i>Key system</a>
                <a href="#config" data-pg="config"><i data-lucide="save" class="i"></i>Config saving</a>
                <a href="#themes" data-pg="themes"><i data-lucide="palette" class="i"></i>Themes</a>
            </div>
            <div class="grp">
                <h6>Components</h6>
                <a href="#elements" data-pg="elements"><i data-lucide="blocks" class="i"></i>Elements</a>
            </div>
            <div class="grp">
                <h6>Reference</h6>
                <a href="#interface" data-pg="interface"><i data-lucide="braces" class="i"></i>Interface API</a>
                <a href="#behavior" data-pg="behavior"><i data-lucide="circle-help" class="i"></i>Behavior and FAQ</a>
            </div>
        </aside>

        <main class="doc" id="doc">

            <article class="pg" id="p-intro" data-t="Introduction" data-g="Get started">
                <p class="eyebrow">Get started</p>
                <h1>Introduction</h1>
                <p class="lead">M-x64 is a flat, square UI library for Roblox executors. One file, one call, and you get
                    a window with tabs, elements, themes, config saving and a key system.</p>
                <h2>Install</h2>
                <p>Load the library with <code>loadstring</code>. It is a single file hosted on GitHub.</p>
                <div class="code" data-f="script.lua">
                    <pre>local M = loadstring(game:HttpGet("https://raw.githubusercontent.com/miraii-x64/M-x64/refs/heads/main/index.lua"))()</pre>
                </div>
                <div class="co note"><i data-lucide="monitor" class="i"></i>
                    <p>Built for PC executors. Mobile is not supported for now.</p>
                </div>
                <h2>Where to go next</h2>
                <div class="cards">
                    <a class="card" href="#quick-start">
                        <div class="ci"><i data-lucide="rocket" class="i"></i></div><b>Quick start</b><span>Build a
                            first window in three steps, or generate the script.</span>
                    </a>
                    <a class="card" href="#elements">
                        <div class="ci"><i data-lucide="blocks" class="i"></i></div><b>Elements</b><span>Toggle, slider,
                            dropdown, keybind, color picker and more.</span>
                    </a>
                    <a class="card" href="#key-system">
                        <div class="ci"><i data-lucide="key-round" class="i"></i></div><b>Key system</b><span>Online
                            list, API or your own function. No server included.</span>
                    </a>
                    <a class="card" href="#themes">
                        <div class="ci"><i data-lucide="palette" class="i"></i></div><b>Themes</b><span>Red Velvet, Gold
                            and Emerald Green, editable live.</span>
                    </a>
                </div>
            </article>

            <article class="pg" id="p-quick-start" data-t="Quick start" data-g="Get started">
                <p class="eyebrow">Get started</p>
                <h1>Quick start</h1>
                <p class="lead">Create a window, add a tab, add elements. Every element takes one table of properties.
                </p>
                <div class="steps">
                    <div class="st">
                        <h3>Load the library</h3>
                        <div class="code">
                            <pre>local M = loadstring(game:HttpGet("https://raw.githubusercontent.com/miraii-x64/M-x64/refs/heads/main/index.lua"))()</pre>
                        </div>
                    </div>
                    <div class="st">
                        <h3>Create a window and a tab</h3>
                        <div class="code">
                            <pre>local Window = M.Create({ Title = "My Hub", Config = true })
local Tab = Window.Tab({ Name = "Main" })</pre>
                        </div>
                    </div>
                    <div class="st">
                        <h3>Add elements</h3>
                        <div class="code">
                            <pre>Tab.Toggle({
	Text = "God mode",
	Default = false,
	Callback = function(State)
		print(State)
	end,
})

Tab.Slider({ Text = "Speed", Min = 16, Max = 120, Default = 16, Step = 2 })
Tab.Button({ Text = "Notify", Callback = function()
	Window.Notify({ Title = "Ready", Text = "Loaded", Type = "Success" })
end })</pre>
                        </div>
                    </div>
                </div>
                <div class="co tip"><i data-lucide="lightbulb" class="i"></i>
                    <p>The splash screen plays first, then the window opens. A built-in Info tab is added at the end.
                    </p>
                </div>
                <h2>Script generator</h2>
                <p>Pick your options and copy the result.</p>
                <div class="gen">
                    <div class="ctl">
                        <label for="g-title">Title<input id="g-title" type="text" value="My Hub" maxlength="40"></label>
                        <label for="g-theme">Theme<select id="g-theme">
                                <option>Red Velvet</option>
                                <option>Gold</option>
                                <option>Emerald Green</option>
                            </select></label>
                        <label for="g-key">Key system<select id="g-key">
                                <option value="none">None</option>
                                <option value="url">Online list</option>
                                <option value="api">API with {Key}</option>
                                <option value="fn">Custom function</option>
                                <option value="keys">Keys in script</option>
                            </select></label>
                        <label class="ck" for="g-cfg"><input id="g-cfg" type="checkbox" checked>Save settings</label>
                        <label class="ck" for="g-ex"><input id="g-ex" type="checkbox" checked>Add example
                            elements</label>
                    </div>
                    <div class="code" data-f="script.lua" id="g-out">
                        <pre></pre>
                    </div>
                </div>
            </article>

            <article class="pg" id="p-window" data-t="Window" data-g="Guides">
                <p class="eyebrow">Guides</p>
                <h1>Window</h1>
                <p class="lead"><code>M.Create(Options)</code> opens the window and returns the <a
                        href="#interface">Interface</a>. Every option is optional.</p>
                <h2>Options</h2>
                <div class="params" data-d="window"></div>
                <h2>Example</h2>
                <div class="code">
                    <pre>local Window = M.Create({
	Title = "My Hub",
	Subtitle = "v2",
	Version = false,
	Config = "MyHub",
	Theme = { Accent = Color3.fromRGB(184, 140, 28) },
})</pre>
                </div>
            </article>

            <article class="pg" id="p-tabs" data-t="Tabs" data-g="Guides">
                <p class="eyebrow">Guides</p>
                <h1>Tabs</h1>
                <p class="lead"><code>Window.Tab(Props)</code> adds a page to the sidebar and returns a tab with every
                    element method.</p>
                <h2>Props</h2>
                <div class="params" data-d="tab"></div>
                <h2>Search</h2>
                <p>The sidebar has a search box. It filters tabs and elements by their text. <kbd>Ctrl</kbd> +
                    <kbd>F</kbd> focuses it.</p>
                <h2>Main tab shortcuts</h2>
                <p><code>Window.Section</code>, <code>Window.Button</code> and the other element methods exist directly
                    on the window. They create or reuse a tab named <code>Main</code>.</p>
                <div class="code">
                    <pre>Window.Button({ Text = "Hello", Callback = function() end })</pre>
                </div>
            </article>

            <article class="pg" id="p-loading" data-t="Loading states" data-g="Guides">
                <p class="eyebrow">Guides</p>
                <h1>Loading states</h1>
                <p class="lead">A loading tab shows a pulsing square next to its name. Its page is covered by a skeleton
                    with a message, and clicks on the page are blocked until loading ends.</p>
                <h2>Usage</h2>
                <div class="code">
                    <pre>local Api = Window.Tab({ Name = "API", Loading = true, LoadingText = "Fetching data..." })

Api.Load(function()
	local Body = game:HttpGet("https://example.com/data.json")
	Api.Label({ Text = Body })
end, "Fetching data...")

Api.SetLoading(true, "Syncing...")
Api.SetLoading(false)
print(Api.IsLoading())</pre>
                </div>
                <h2>Methods</h2>
                <div class="params" data-d="loading"></div>
                <div class="co note"><i data-lucide="info" class="i"></i>
                    <p>Inside <code>Load</code>, an error is printed with <code>warn</code> and loading still stops.</p>
                </div>
            </article>

            <article class="pg" id="p-notifications" data-t="Notifications" data-g="Guides">
                <p class="eyebrow">Guides</p>
                <h1>Notifications</h1>
                <p class="lead">Toasts appear in a corner of the window, grow to fit their text and close on their own.
                </p>
                <div class="code">
                    <pre>Window.Notify({
	Title = "Saved",
	Text = "Config written",
	Duration = 3,
	Type = "Success",
})</pre>
                </div>
                <h2>Props</h2>
                <div class="params" data-d="notify"></div>
            </article>

            <article class="pg" id="p-key-system" data-t="Key system" data-g="Guides">
                <p class="eyebrow">Guides</p>
                <h1>Key system</h1>
                <p class="lead">M-x64 only draws the key screen. You bring your own keys and your own server. The window
                    opens after a key is accepted.</p>
                <h2>Choose a source</h2>
                <div class="cg">
                    <div class="cg-t"><button class="on" type="button">Online list</button><button
                            type="button">API</button><button type="button">Validate</button><button type="button">In
                            script</button></div>
                    <div class="cg-p on">
                        <div class="code">
                            <pre>M.Create({
	KeySystem = {
		Url = "https://my-server.com/keys.txt",
		Remember = true,
	},
})</pre>
                        </div>
                    </div>
                    <div class="cg-p">
                        <div class="code">
                            <pre>M.Create({
	KeySystem = {
		Url = "https://my-server.com/check?key={Key}",
		Timeout = 8,
	},
})</pre>
                        </div>
                    </div>
                    <div class="cg-p">
                        <div class="code">
                            <pre>M.Create({
	KeySystem = {
		Validate = function(Key)
			return Key == "my-key"
		end,
	},
})</pre>
                        </div>
                    </div>
                    <div class="cg-p">
                        <div class="code">
                            <pre>M.Create({
	KeySystem = {
		Keys = { "KEY-1", "KEY-2" },
	},
})</pre>
                        </div>
                    </div>
                </div>
                <h2>Options</h2>
                <div class="params" data-d="keys"></div>
                <h2>API answers</h2>
                <p>With <code>{Key}</code> in the link, the server can answer in JSON or plain text.</p>
                <div class="code" data-f="response.json">
                    <pre>{ "valid": true }</pre>
                </div>
                <p>Plain text <code>true</code> or <code>valid</code> also works. A list link can return one key per
                    line or a JSON array.</p>
                <div class="co warn"><i data-lucide="triangle-alert" class="i"></i>
                    <p>Keys written in the script can be read by anyone with the script. Use <code>Url</code> or
                        <code>Validate</code> for anything that matters.</p>
                </div>
            </article>

            <article class="pg" id="p-config" data-t="Config saving" data-g="Guides">
                <p class="eyebrow">Guides</p>
                <h1>Config saving</h1>
                <p class="lead">Set <code>Config = true</code> or a name and the library keeps your settings between
                    runs.</p>
                <div class="code">
                    <pre>M.Create({ Config = "MyHub" })</pre>
                </div>
                <p>Values are saved to <code>M-x64/&lt;name&gt;.json</code> through the executor file functions. They
                    are restored on the next run, written every second when something changed, and once more on close.
                    <code>true</code> uses the PlaceId as the name.</p>
                <h2>What is saved</h2>
                <ul>
                    <li>Toggles, sliders, textboxes, dropdowns, keybinds and color pickers</li>
                    <li>The theme</li>
                    <li>The window size</li>
                </ul>
                <div class="co note"><i data-lucide="info" class="i"></i>
                    <p>If the executor has no file functions, saving is skipped and everything else works. Use
                        <code>Save = false</code> on an element to keep it out of the file, or <code>Flag</code> to name
                        its saved value.</p>
                </div>
            </article>

            <article class="pg" id="p-themes" data-t="Themes" data-g="Guides">
                <p class="eyebrow">Guides</p>
                <h1>Themes</h1>
                <p class="lead">The Info tab has a Theme section with a preset menu, a color picker for each color and a
                    reset button. Changes apply live and are saved with the config.</p>
                <h2>Presets</h2>
                <div class="sw">
                    <div><span><i style="background:#0a090b"></i><i style="background:#2e272b"></i><i
                                style="background:#8e1430"></i><i style="background:#b01c3c"></i></span>Red Velvet</div>
                    <div><span><i style="background:#0c0b08"></i><i style="background:#302a1b"></i><i
                                style="background:#b88c1c"></i><i style="background:#e0b034"></i></span>Gold</div>
                    <div><span><i style="background:#080c0a"></i><i style="background:#1c2d24"></i><i
                                style="background:#108054"></i><i style="background:#20a870"></i></span>Emerald Green
                    </div>
                </div>
                <p>Red Velvet is the default.</p>
                <h2>Custom colors</h2>
                <p>Pass any of these keys to <code>Theme</code> as a <code>Color3</code>.</p>
                <div class="params" data-d="colors"></div>
                <div class="code">
                    <pre>M.Create({
	Theme = {
		Accent = Color3.fromRGB(16, 128, 84),
		Danger = Color3.fromRGB(32, 168, 112),
	},
})</pre>
                </div>
            </article>

            <article class="pg" id="p-elements" data-t="Elements" data-g="Components">
                <p class="eyebrow">Components</p>
                <h1>Elements</h1>
                <p class="lead">All methods are called on a tab, for example <code>Tab.Toggle({ ... })</code>.</p>

                <h2>Section and Divider</h2>
                <div class="params" data-d="section"></div>
                <p>Returns <code>Set(Text)</code>, <code>Get()</code> and <code>SetOpen(Boolean)</code>.
                    <code>Tab.Divider()</code> adds a thin rule.</p>

                <h2>Label</h2>
                <p>Muted wrapped text. Returns <code>Set(Text)</code> and <code>Get()</code>.</p>
                <div class="code">
                    <pre>local Info = Tab.Label({ Text = "Ready" })
Info.Set("Running")</pre>
                </div>

                <h2>Button</h2>
                <div class="params" data-d="button"></div>

                <h2>ConfirmButton</h2>
                <p>Changes to "Click again to confirm" on the first click and runs the callback on the second. Same
                    props as Button, without <code>Description</code>.</p>

                <h2>Toggle</h2>
                <div class="code">
                    <pre>local Godmode = Tab.Toggle({
	Text = "God mode",
	Default = false,
	Callback = function(State) end,
})

Godmode.Set(true)
print(Godmode.Get())</pre>
                </div>

                <h2>Slider</h2>
                <div class="params" data-d="slider"></div>

                <h2>Dropdown</h2>
                <div class="code">
                    <pre>local Mode = Tab.Dropdown({
	Text = "Mode",
	Options = { "Legit", "Rage", "Off" },
	Default = "Off",
	Multi = false,
	Callback = function(Value) end,
})

Mode.SetOptions({ "A", "B", "C" })</pre>
                </div>
                <p>The list floats above the window and closes when you click outside it. With more than 6 options a
                    search field appears. With <code>Multi = true</code> the value is a table of selected options.</p>

                <h2>Textbox</h2>
                <div class="params" data-d="textbox"></div>

                <h2>Keybind</h2>
                <div class="params" data-d="keybind"></div>
                <p>Click to rebind, right-click to unbind. Typing in chat does not trigger or capture a bind.</p>

                <h2>Progress</h2>
                <p>Props: <code>Text</code> and <code>Default</code> (0 to 100). Returns <code>Set(Value)</code> and
                    <code>Get()</code>.</p>

                <h2>ColorPicker</h2>
                <p>A swatch, a hex field and R, G, B sliders. Props: <code>Text</code>, <code>Default</code>
                    (<code>Color3</code>) and <code>Callback(Color)</code>.</p>

                <h2>Flag and Save</h2>
                <p>Toggle, Slider, Dropdown, Textbox, Keybind and ColorPicker accept two more props.</p>
                <div class="params" data-d="flag"></div>
            </article>

            <article class="pg" id="p-interface" data-t="Interface API" data-g="Reference">
                <p class="eyebrow">Reference</p>
                <h1>Interface API</h1>
                <p class="lead">What <code>M.Create</code> returns.</p>
                <div class="params" data-d="interface"></div>
                <p>Every saved element returns <code>Set</code> and <code>Get</code>. A tab also has
                    <code>Select()</code>, to switch to it from code.</p>
            </article>

            <article class="pg" id="p-behavior" data-t="Behavior and FAQ" data-g="Reference">
                <p class="eyebrow">Reference</p>
                <h1>Behavior and FAQ</h1>
                <p class="lead">How the library behaves at runtime.</p>
                <h2>Behavior</h2>
                <ul>
                    <li><b>Roblox Studio.</b> The library does nothing and returns an inert object, so scripts do not
                        error.</li>
                    <li><b>Parent.</b> The GUI goes in <code>gethui()</code> when the executor has it, otherwise in
                        PlayerGui.</li>
                    <li><b>Toggle key.</b> <kbd>Right Shift</kbd> shows and hides the window. Rebind it in the Info tab.
                    </li>
                    <li><b>Resize.</b> Drag the grip in the bottom-right corner. Minimum size is 380 by 260.</li>
                    <li><b>Close.</b> The red square in the title bar asks for confirmation first.</li>
                    <li><b>Platform.</b> PC executors only for now.</li>
                </ul>
                <h2>FAQ</h2>
                <div class="acc">
                    <details>
                        <summary>Nothing shows up in Studio<i data-lucide="chevron-down" class="i"></i></summary>
                        <div class="ab">
                            <p>This is on purpose. In Studio the library returns an inert object. Run the script in an
                                executor.</p>
                        </div>
                    </details>
                    <details>
                        <summary>My settings are not saved<i data-lucide="chevron-down" class="i"></i></summary>
                        <div class="ab">
                            <p>Set <code>Config</code> in <code>M.Create</code>. The executor must also provide
                                <code>writefile</code>, <code>readfile</code>, <code>isfile</code>,
                                <code>makefolder</code> and <code>isfolder</code>. Without them saving is skipped.</p>
                        </div>
                    </details>
                    <details>
                        <summary>My key is rejected<i data-lucide="chevron-down" class="i"></i></summary>
                        <div class="ab">
                            <p>If you use <code>Url</code>, open the link in a browser first and check the answer
                                format. Raise <code>Timeout</code> if your server is slow. Errors inside
                                <code>Validate</code> count as an invalid key.</p>
                        </div>
                    </details>
                    <details>
                        <summary>How do I hide the window?<i data-lucide="chevron-down" class="i"></i></summary>
                        <div class="ab">
                            <p>Press <kbd>Right Shift</kbd>, or call <code>Window.SetVisible(false)</code>.</p>
                        </div>
                    </details>
                </div>
                <p class="foot">M-x64 <span id="ver2">0.20.2</span>. The library is in beta and the API may change.</p>
            </article>

            <nav class="nxt" id="nxt" aria-label="Pages"></nav>
        </main>

        <aside class="toc" id="toc" aria-label="On this page"></aside>
    </div>

    <div class="pal" id="pal" role="dialog" aria-label="Search documentation">
        <div class="pal-b">
            <div class="pal-i"><i data-lucide="search" class="i"></i><input id="pq" type="text"
                    placeholder="Search documentation" autocomplete="off" aria-label="Search"><kbd class="kbd">Esc</kbd>
            </div>
            <div class="pal-r" id="pr"></div>
            <div class="pal-f"><span>Up and down to move</span><span>Enter to open</span></div>
        </div>
    </div>

    <script>
        (function () {
            var $ = function (s, r) { return (r || document).querySelector(s); };
            var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
            var root = document.documentElement;
            var icons = function () { if (window.lucide) lucide.createIcons(); };

            try { var t = localStorage.getItem("mx-theme"); if (t) root.setAttribute("data-theme", t); } catch (e) { }
            $("#theme").addEventListener("click", function () {
                var cur = root.getAttribute("data-theme") || "dark";
                var next = cur === "dark" ? "light" : "dark";
                root.setAttribute("data-theme", next);
                try { localStorage.setItem("mx-theme", next); } catch (e) { }
            });
            if (/Mac|iPhone|iPad/.test(navigator.platform || navigator.userAgent)) $("#sk").textContent = "\u2318 K";

            var D = {
                window: [
                    ["Title", "string", '"M-x64"', "Name in the title bar."],
                    ["Subtitle", "string | false", '"BETA"', "Tag next to the title. <code>false</code> hides it."],
                    ["Version", "string | false", "library version", "Version label. <code>false</code> hides it."],
                    ["Theme", "table", "", 'Starting colors as <code>Color3</code> values. See <a href="#themes">Themes</a>.'],
                    ["Config", "true | string", "", "Turns on config saving. <code>true</code> uses the PlaceId as the file name."],
                    ["KeySystem", "table", "", 'Asks for a key before the window opens. See <a href="#key-system">Key system</a>.'],
                    ["LatestVersion", "string", "", "If it differs from the library version, the Info tab shows an update notice."]
                ],
                tab: [
                    ["Name", "string", "", "Label in the sidebar. Also used in default flags.", 1],
                    ["Icon", "string", "", 'Optional image asset id, for example <code>"rbxassetid://123"</code>.'],
                    ["Loading", "boolean", "", "Starts the tab in its loading state."],
                    ["LoadingText", "string", '"Loading..."', "Message shown while loading."]
                ],
                loading: [
                    ["Load(Function, Message)", "method", "", "Starts loading, runs the function, stops loading when it ends."],
                    ["SetLoading(State, Message)", "method", "", "Turns loading on or off by hand."],
                    ["IsLoading()", "method", "", "Returns <code>true</code> while loading."]
                ],
                notify: [
                    ["Title", "string", "window title", "Heading of the toast."],
                    ["Text", "string", "", "Message body. The toast grows to fit it."],
                    ["Duration", "number", "3", "Seconds. A bar shows the time left."],
                    ["Type", "string", "", '<code>"Success"</code> or <code>"Error"</code>. Anything else uses the accent color.']
                ],
                keys: [
                    ["Key", "string", "", "One key written in the script."],
                    ["Keys", "{string}", "", "Several keys written in the script."],
                    ["Url", "string", "", "A link to an online list: one key per line, or a JSON array. If the link contains <code>{Key}</code>, it is called as an API with the typed key."],
                    ["Timeout", "number", "10", "Seconds to wait for the Url."],
                    ["Validate", "function", "", "<code>function(Key) return true end</code>. Your own check. Errors count as invalid."],
                    ["GetKey", "function", "", "If set, the screen shows a get-key button that calls it."],
                    ["Note", "string", "", "Text under the heading."],
                    ["Remember", "boolean", "", "Stores an accepted key in a file and reuses it next time."]
                ],
                colors: [
                    ["Background", "Color3", "", "Window background."],
                    ["Surface", "Color3", "", "Cards and rows."],
                    ["Raised", "Color3", "", "Buttons, inputs and hover fills."],
                    ["Border", "Color3", "", "Hairlines and outlines."],
                    ["Text", "Color3", "", "Main text."],
                    ["Muted", "Color3", "", "Secondary text."],
                    ["Accent", "Color3", "", "Buttons and active states."],
                    ["Danger", "Color3", "", "Close button and warnings."],
                    ["Success", "Color3", "", "Success toasts."],
                    ["Error", "Color3", "", "Error toasts."]
                ],
                section: [
                    ["Text", "string", "", "Section title, shown in capitals.", 1],
                    ["Collapsible", "boolean", "", "Click the title to fold the elements below it."],
                    ["Open", "boolean", "true", "Initial state when collapsible."]
                ],
                button: [
                    ["Text", "string", "", "Button label.", 1],
                    ["Description", "string", "", "Optional second line."],
                    ["Callback", "function", "", "Runs on click. Errors are caught and do not break the UI."]
                ],
                slider: [
                    ["Text", "string", "", "Label.", 1],
                    ["Min", "number", "0", "Lowest value."],
                    ["Max", "number", "100", "Highest value."],
                    ["Default", "number", "", "Starting value."],
                    ["Step", "number", "1", "Increment."],
                    ["Callback", "function", "", "Receives the new value."]
                ],
                textbox: [
                    ["Text", "string", "", "Label.", 1],
                    ["Placeholder", "string", "", "Hint shown when empty."],
                    ["Default", "string", "", "Starting text."],
                    ["Callback", "function", "", "Receives the text."]
                ],
                keybind: [
                    ["Text", "string", "", "Label.", 1],
                    ["Default", "Enum.KeyCode", "", "Starting key."],
                    ["Callback", "function", "", "Runs when the key is pressed."]
                ],
                flag: [
                    ["Flag", "string", '"TabName/Text"', "Name of the saved value."],
                    ["Save", "boolean", "true", "<code>false</code> keeps the element out of the config."]
                ],
                interface: [
                    ["Tab(Props)", "method", "", 'Adds a tab. See <a href="#tabs">Tabs</a>.'],
                    ["Notify(Props)", "method", "", 'Shows a toast. See <a href="#notifications">Notifications</a>.'],
                    ["OnClose(Callback)", "method", "", "Runs when the window is closed. Runs at once if it is already closed."],
                    ["SetVisible(Boolean)", "method", "", "Shows or hides the window."],
                    ["Destroy()", "method", "", "Closes the window and cleans up its connections."],
                    ["Screen", "ScreenGui", "", "The GUI instance."],
                    ["Version", "string", "", "Library version."],
                    ["Section, Label, Button, ConfirmButton, Toggle, Slider, Dropdown, Textbox, Keybind, Progress, ColorPicker, Divider", "methods", "", "Shortcuts that add the element to the Main tab."]
                ]
            };
            $$(".params").forEach(function (box) {
                var rows = D[box.getAttribute("data-d")] || [];
                box.innerHTML = rows.map(function (r) {
                    return '<div class="pf"><div class="pf-h"><code class="pn">' + r[0].replace(/&/g, "&amp;").replace(/</g, "&lt;") + '</code><span class="ty">' + r[1] + "</span>" +
                        (r[2] ? '<span class="df">default ' + r[2].replace(/"/g, "&quot;") + "</span>" : "") +
                        (r[4] ? '<span class="rq">required</span>' : "") + "</div><p>" + r[3] + "</p></div>";
                }).join("");
            });

            var hl = function (src) {
                var esc = src.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
                return esc.replace(/(--[^\n]*)|("(?:[^"\\\n]|\\.)*")|\b(local|function|end|if|then|else|elseif|for|in|do|while|return|not|and|or|nil|true|false)\b|\b([A-Za-z_]\w*)(?=\()|\b(\d+(?:\.\d+)?)\b/g, function (m, c, s, k, f, n) {
                    if (c) return '<span class="c">' + c + "</span>";
                    if (s) return '<span class="s">' + s + "</span>";
                    if (k) return '<span class="k">' + k + "</span>";
                    if (f) return '<span class="fnc">' + f + "</span>";
                    if (n) return '<span class="n">' + n + "</span>";
                    return m;
                });
            };
            var copyText = function (btn, text, pre) {
                var label = btn.querySelector("span");
                var done = function () { btn.classList.add("ok"); label.textContent = "Copied"; setTimeout(function () { btn.classList.remove("ok"); label.textContent = "Copy"; }, 1500); };
                var fb = function () { var r = document.createRange(); r.selectNodeContents(pre); var s = getSelection(); s.removeAllRanges(); s.addRange(r); label.textContent = "Selected"; };
                try { navigator.clipboard.writeText(text).then(done, fb); } catch (e) { fb(); }
            };
            var decorate = function (box) {
                var pre = $("pre", box);
                var f = box.getAttribute("data-f");
                if (f && !$(".fn", box)) { var h = document.createElement("div"); h.className = "fn"; h.innerHTML = '<i data-lucide="file-code-2" class="i"></i>' + f; box.insertBefore(h, pre); }
                if (f && /json/.test(f)) { /* plain */ } else pre.innerHTML = hl(pre.textContent);
                var btn = document.createElement("button");
                btn.type = "button"; btn.className = "cp"; btn.setAttribute("aria-label", "Copy code");
                btn.innerHTML = '<i data-lucide="copy" class="i"></i><span>Copy</span>';
                btn.addEventListener("click", function () { copyText(btn, pre.textContent, pre); });
                box.appendChild(btn);
            };

            var gen = function () {
                var title = $("#g-title").value.replace(/\\/g, "\\\\").replace(/"/g, '\\"') || "My Hub";
                var th = $("#g-theme").value, key = $("#g-key").value, cfg = $("#g-cfg").checked, ex = $("#g-ex").checked;
                var o = ['\tTitle = "' + title + '",'];
                if (cfg) o.push("\tConfig = true,");
                if (th === "Gold") o.push("\tTheme = {\n\t\tAccent = Color3.fromRGB(184, 140, 28),\n\t\tDanger = Color3.fromRGB(224, 176, 52),\n\t},");
                if (th === "Emerald Green") o.push("\tTheme = {\n\t\tAccent = Color3.fromRGB(16, 128, 84),\n\t\tDanger = Color3.fromRGB(32, 168, 112),\n\t},");
                var ks = {
                    url: '\t\tUrl = "https://example.com/keys.txt",',
                    api: '\t\tUrl = "https://example.com/check?key={Key}",',
                    fn: '\t\tValidate = function(Key)\n\t\t\treturn Key == "your-key"\n\t\tend,',
                    keys: '\t\tKeys = { "KEY-1", "KEY-2" },'
                };
                if (key !== "none") o.push("\tKeySystem = {\n" + ks[key] + "\n\t\tRemember = true,\n\t},");
                var s = 'local M = loadstring(game:HttpGet("https://raw.githubusercontent.com/miraii-x64/M-x64/refs/heads/main/index.lua"))()\n\nlocal Window = M.Create({\n' + o.join("\n") + "\n})\n";
                if (ex) s += '\nlocal Tab = Window.Tab({ Name = "Main" })\n\nTab.Toggle({\n\tText = "Enabled",\n\tDefault = false,\n\tCallback = function(State)\n\t\tprint(State)\n\tend,\n})\n\nWindow.Notify({ Title = "Ready", Text = "Loaded", Type = "Success" })\n';
                var pre = $("#g-out pre"); pre.textContent = s; pre.innerHTML = hl(s);
                pre.setAttribute("data-raw", s);
            };

            $$(".code").forEach(function (b) { if (b.id !== "g-out") decorate(b); });
            gen();
            (function () {
                var box = $("#g-out"), pre = $("pre", box);
                var h = document.createElement("div"); h.className = "fn"; h.innerHTML = '<i data-lucide="file-code-2" class="i"></i>script.lua'; box.insertBefore(h, pre);
                var btn = document.createElement("button");
                btn.type = "button"; btn.className = "cp"; btn.setAttribute("aria-label", "Copy code");
                btn.innerHTML = '<i data-lucide="copy" class="i"></i><span>Copy</span>';
                btn.addEventListener("click", function () { copyText(btn, pre.getAttribute("data-raw") || pre.textContent, pre); });
                box.appendChild(btn);
            })();
            $$(".gen input, .gen select").forEach(function (el) { el.addEventListener("input", gen); el.addEventListener("change", gen); });

            $$(".cg").forEach(function (g) {
                var bs = $$(".cg-t button", g), ps = $$(".cg-p", g);
                bs.forEach(function (b, i) {
                    b.addEventListener("click", function () {
                        bs.forEach(function (x, j) { x.classList.toggle("on", i === j); ps[j].classList.toggle("on", i === j); });
                    });
                });
            });

            var pages = $$(".pg"), order = pages.map(function (p) { return p.id.slice(2); });
            var links = $$(".side a"), toc = $("#toc"), nxt = $("#nxt"), cur = null, heads = [];
            var title = function (id) { return $("#p-" + id).getAttribute("data-t"); };

            var buildToc = function (pg) {
                heads = $$("h2", pg);
                heads.forEach(function (h, i) { h.id = "h-" + pg.id.slice(2) + "-" + i; });
                toc.innerHTML = heads.length > 1 ? '<h6><i data-lucide="align-left" class="i"></i>On this page</h6><div class="toc-l">' + heads.map(function (h) { return '<a href="#" data-h="' + h.id + '">' + h.textContent + "</a>"; }).join("") + "</div>" : "";
                $$("a", toc).forEach(function (a) { a.addEventListener("click", function (e) { e.preventDefault(); document.getElementById(a.getAttribute("data-h")).scrollIntoView({ behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth" }); }); });
            };
            var spy = function () {
                var y = window.scrollY + 90, on = null;
                heads.forEach(function (h) { if (h.getBoundingClientRect().top + window.scrollY <= y) on = h.id; });
                if (!on && heads[0]) on = heads[0].id;
                $$("a", toc).forEach(function (a) { a.classList.toggle("on", a.getAttribute("data-h") === on); });
            };
            var buildNext = function (id) {
                var i = order.indexOf(id), p = order[i - 1], n = order[i + 1], h = "";
                if (p) h += '<a href="#' + p + '"><small>Previous</small><b><i data-lucide="arrow-left" class="i"></i>' + title(p) + "</b></a>";
                if (n) h += '<a class="r" href="#' + n + '"><small>Next</small><b>' + title(n) + '<i data-lucide="arrow-right" class="i"></i></b></a>';
                nxt.innerHTML = h;
            };

            var show = function (id, hid) {
                if (order.indexOf(id) < 0) id = "intro";
                if (cur !== id) {
                    pages.forEach(function (p) { p.classList.toggle("on", p.id === "p-" + id); });
                    links.forEach(function (a) { a.classList.toggle("on", a.getAttribute("data-pg") === id); });
                    buildToc($("#p-" + id)); buildNext(id); icons();
                    cur = id;
                    window.scrollTo(0, 0);
                    document.title = title(id) + " - M-x64 docs";
                }
                if (hid) { var el = document.getElementById(hid); if (el) el.scrollIntoView(); }
                closeMenu(); spy();
            };
            var route = function () { show((location.hash || "#intro").slice(1)); };
            addEventListener("hashchange", route);
            addEventListener("scroll", spy, { passive: true });

            var side = $("#side"), scrim = $("#scrim");
            var closeMenu = function () { side.classList.remove("on"); scrim.classList.remove("on"); };
            $("#menu").addEventListener("click", function () { side.classList.toggle("on"); scrim.classList.toggle("on"); });
            scrim.addEventListener("click", closeMenu);

            var idx = [];
            pages.forEach(function (p) {
                var id = p.id.slice(2), g = p.getAttribute("data-t");
                idx.push({ page: id, hid: null, label: g, sub: p.getAttribute("data-g"), text: p.textContent.toLowerCase(), icon: "file-text", head: 1 });
                $$("h2", p).forEach(function (h, i) { idx.push({ page: id, hid: "h-" + id + "-" + i, label: h.textContent, sub: g, text: h.textContent.toLowerCase(), icon: "hash", head: 1 }); });
            });
            var pal = $("#pal"), pq = $("#pq"), pr = $("#pr"), sel = 0, res = [];
            var render = function () {
                var q = pq.value.trim().toLowerCase(), toks = q.split(/\s+/).filter(Boolean);
                if (!toks.length) { res = idx.filter(function (x) { return !x.hid; }); }
                else {
                    res = idx.map(function (x) {
                        var l = x.label.toLowerCase(), sc = 0;
                        var inL = toks.every(function (t) { return l.indexOf(t) >= 0; });
                        if (inL) sc = 100 - (l.indexOf(toks[0]) === 0 ? 0 : 10) + (x.hid ? 0 : 5);
                        else if (toks.every(function (t) { return x.text.indexOf(t) >= 0; }) && !x.hid) sc = 20;
                        return { x: x, sc: sc };
                    }).filter(function (r) { return r.sc > 0; }).sort(function (a, b) { return b.sc - a.sc; }).slice(0, 9).map(function (r) { return r.x; });
                }
                sel = 0;
                pr.innerHTML = res.length ? res.map(function (r, i) {
                    return '<a href="#' + r.page + '" data-i="' + i + '" class="' + (i === 0 ? "on" : "") + '"><i data-lucide="' + r.icon + '" class="i"></i>' + r.label.replace(/</g, "&lt;") + "<small>" + r.sub + "</small></a>";
                }).join("") : '<div class="pal-e">No result for this search.</div>';
                icons();
                $$("a", pr).forEach(function (a) {
                    a.addEventListener("click", function (e) { e.preventDefault(); go(+a.getAttribute("data-i")); });
                    a.addEventListener("mousemove", function () { mark(+a.getAttribute("data-i")); });
                });
            };
            var mark = function (i) { sel = i; $$("a", pr).forEach(function (a, j) { a.classList.toggle("on", i === j); }); };
            var openP = function () { pal.classList.add("on"); pq.value = ""; render(); pq.focus(); };
            var closeP = function () { pal.classList.remove("on"); };
            var go = function (i) {
                var r = res[i]; if (!r) return;
                closeP(); cur = null;
                if (location.hash.slice(1) !== r.page) { history.pushState(null, "", "#" + r.page); }
                show(r.page, r.hid);
            };
            $("#open-s").addEventListener("click", openP);
            pal.addEventListener("click", function (e) { if (e.target === pal) closeP(); });
            pq.addEventListener("input", render);
            addEventListener("keydown", function (e) {
                var tag = (e.target.tagName || "").toLowerCase();
                if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "k") { e.preventDefault(); pal.classList.contains("on") ? closeP() : openP(); return; }
                if (e.key === "/" && tag !== "input" && tag !== "textarea" && tag !== "select") { e.preventDefault(); openP(); return; }
                if (!pal.classList.contains("on")) return;
                if (e.key === "Escape") closeP();
                else if (e.key === "ArrowDown") { e.preventDefault(); mark(Math.min(sel + 1, res.length - 1)); $$("a", pr)[sel] && $$("a", pr)[sel].scrollIntoView({ block: "nearest" }); }
                else if (e.key === "ArrowUp") { e.preventDefault(); mark(Math.max(sel - 1, 0)); $$("a", pr)[sel] && $$("a", pr)[sel].scrollIntoView({ block: "nearest" }); }
                else if (e.key === "Enter") { e.preventDefault(); go(sel); }
            });

            icons();
            route();
        })();
    </script>

</body>

</html>
