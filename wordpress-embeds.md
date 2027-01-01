# WordPress embed code

One block per page. On each WordPress page, replace the existing Custom HTML block with the code below (layout "No Sidebar, Full Width", nothing else in the block).

The code loads the tool from GitHub Pages, sizes the frame to fit, follows the page's scrolling, keeps the page's address in step with the view, and makes "Copy link to this view" copy the WordPress page's address. `?embed` hides the tool's own logo and title, since the page supplies them. Only the address and title differ between tools.

GitHub Pages caches files for about 10 minutes, so a merged update can take that long to appear.

The Fiscal Monitor keeps its own code, in the [FiscalMonitor repository](https://github.com/trevortombe/FiscalMonitor/blob/main/explorer/README.md).

## Quarterly Government Finances Explorer

Page: https://financesofthenation.ca/qtrdata/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Quarterly-Finances/explorer/quarterly_finances_explorer.html?embed"
        title="Quarterly Government Finances Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Government Finances Explorer

Page: https://financesofthenation.ca/government-finances/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/government_finances.html?embed"
        title="Government Finances Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Government Spending Explorer

Page: https://financesofthenation.ca/spending/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/spending_explorer.html?embed"
        title="Government Spending Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Federal and Provincial Debt Explorer

Page: https://financesofthenation.ca/debt/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/debt_explorer.html?embed"
        title="Federal and Provincial Debt Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## National Balance Sheet Explorer

Page: https://financesofthenation.ca/national-balance-sheet/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/national_balance_sheet_explorer.html?embed"
        title="National Balance Sheet Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Federal Fiscal Balances Explorer

Page: https://financesofthenation.ca/federal-fiscal-balances/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/federal_fiscal_balances.html?embed"
        title="Federal Fiscal Balances Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Aggregate Federal Transfers Explorer

Page: https://financesofthenation.ca/historical-federal-transfers/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/aggregate_transfers.html?embed"
        title="Aggregate Federal Transfers Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Major Federal Transfers Explorer

Page: https://financesofthenation.ca/transfers/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/major_transfers.html?embed"
        title="Major Federal Transfers Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Equalization Payments Simulator

Page: https://financesofthenation.ca/equalization/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/equalization.html?embed"
        title="Equalization Payments Simulator" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Tax Rates Explorer

Page: https://financesofthenation.ca/statutory-tax-rates/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/fon-tax-rates-explorer.html?embed"
        title="Tax Rates Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Personal Income Tax Simulator

Page: https://financesofthenation.ca/personal-income-tax-simulator/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/pit-simulator.html?embed"
        title="Personal Income Tax Simulator" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Income Statistics Explorer

Page: https://financesofthenation.ca/t1-income-statistics/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/income_statistics_explorer.html?embed"
        title="Income Statistics Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Macroeconomic Data Explorer

Page: https://financesofthenation.ca/macrodata/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/macro_data.html?embed"
        title="Macroeconomic Data Explorer" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Marginal Effective Tax Rate Simulator

Page: https://financesofthenation.ca/metr/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/metr-simulator.html?embed"
        title="Marginal Effective Tax Rate Simulator" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## International Fiscal Comparisons

Page: https://financesofthenation.ca/international-fiscal-comparisons/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/international_comparisons.html?embed"
        title="International Fiscal Comparisons" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```

## Long-Run Fiscal Gaps

Page: https://financesofthenation.ca/fiscal-gap-simulator/

```html
<iframe id="fon-tool" class="fon-tool"
        data-src="https://trevortombe.github.io/Finances-of-the-Nation/Tools/fiscal_gap_explorer.html?embed"
        title="Long-Run Fiscal Gaps" allow="clipboard-write"
        style="display:block;width:100%;height:1500px;border:0;overflow:hidden"
        scrolling="no"></iframe>
<script>
  (function () {
    var f = document.getElementById("fon-tool"), queued = false;
    f.src = f.getAttribute("data-src") + location.hash;
    function view() {
      queued = false;
      if (!f.contentWindow) return;
      f.contentWindow.postMessage({ fonView: { top: -f.getBoundingClientRect().top, height: window.innerHeight },
                                    fonPage: location.href.split("#")[0] }, "*");
    }
    function queue() { if (!queued) { queued = true; requestAnimationFrame(view); } }
    window.addEventListener("message", function (e) {
      if (e.source !== f.contentWindow || !e.data) return;
      if (e.data.fonHeight) { f.style.height = Math.ceil(e.data.fonHeight) + 20 + "px"; queue(); }
      if (typeof e.data.fonScrollTo === "number")
        window.scrollTo({ top: f.getBoundingClientRect().top + window.pageYOffset + e.data.fonScrollTo, behavior: "smooth" });
      if (typeof e.data.fonHash === "string" && /^(#[^\s"]*)?$/.test(e.data.fonHash))
        history.replaceState(history.state, "", location.pathname + location.search + e.data.fonHash);
    });
    window.addEventListener("scroll", queue, { passive: true });
    window.addEventListener("resize", queue);
    f.addEventListener("load", queue);
  })();
</script>
```
