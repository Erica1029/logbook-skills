// Optional browser checks for the offline picker in the extracted ISD package.
const { chromium } = require('playwright')
const { pathToFileURL } = require('node:url')
const path = require('node:path')
const fs = require('node:fs')
const assert = require('node:assert/strict')
const [scratch, source, titles] = process.argv.slice(2)
if (!scratch || !source || !fs.statSync(scratch).isDirectory() || !fs.statSync(source).isFile())
  throw new Error('Pass a scratch folder and an extracted Choose-Courses.html')
const expected = 'SD5512 SD5514 SD5532 SD5538'
async function check(){
  const browser = await chromium.launch({headless:true, executablePath:process.env.LOGBOOK_CHROME || undefined})
  try {
    const context = await browser.newContext({viewport:{width:1140,height:660},deviceScaleFactor:2,offline:true})
    const page = await context.newPage()
    const unexpected = []
    page.on('request',r=>{ if(!r.url().startsWith('file:')) unexpected.push(r.resourceType()) })
    page.on('pageerror',e=>unexpected.push(e.message))
    await page.addInitScript(()=>{
      Object.defineProperty(navigator,'clipboard',{value:{writeText:async text=>{
        if(window.blockCopy)throw new Error('disabled')
        window.copyResult=text
      }}})
    })
    await page.goto(pathToFileURL(path.resolve(source)).href)
    const codes=page.locator('#codes')
    const choose=term=>page.locator('[data-term="'+term+'"]').click()
    const click=id=>page.locator('#'+id).click()
    const size=async w=>{
      await page.setViewportSize({width:w,height:800})
      assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth), 'overflow '+w)
    }
    assert.equal(await codes.inputValue(),expected)
    await page.screenshot({path:path.join(scratch,'courses.png')})
    for(const [term,count] of [[1,15],[2,12],[3,2],[0,29]]){
      await choose(term)
      assert.equal(await page.locator('input').count(),count)
      for(const width of [320,360,390,480,768,800,801,930,1100,1440]){
        await size(width)
        await click('lang')
        await size(width)
        await click('lang')
      }
    }
    await choose(1)
    await page.locator('input[value="SD5008"]').check()
    await choose(3)
    assert.equal(await codes.inputValue(), expected+' SD5008')
    await click('copy')
    assert.equal(await page.evaluate(()=>window.copyResult),expected+' SD5008')
    await click('clear')
    assert.equal(await codes.inputValue(),'')
    assert.ok(await page.locator('#copy').isDisabled())
    await click('reset')
    assert.equal(await codes.inputValue(),expected)
    await page.evaluate(()=>{window.blockCopy=true})
    await click('copy')
    assert.ok((await page.locator('#feedback').textContent()).includes('⌘C'))
    assert.ok(await codes.evaluate(el=>el.selectionStart===0 && el.selectionEnd===el.value.length))
    await click('lang')
    assert.equal(await page.locator('h1').textContent(),'Choose subjects')
    await size(390)
    await page.screenshot({path:path.join(scratch,'picker-mobile.png')})
    if(titles){
      await page.goto(pathToFileURL(path.resolve(titles)).href)
      const labels = ['🛠 SD5512 Prototyping','📊 SD5514 Visualisation','🔬 SD5532 Systems','🎨 SD5538 Studio']
      const copied = () => page.evaluate(()=>window.copyResult)
      assert.equal(await page.locator('#selected button').count(),4)
      assert.equal(await page.locator('#others button').count(),8)
      await size(1000)
      await page.screenshot({path:path.join(scratch,'chat-titles.png')})
      for (const lang of ['zh-Hans','en']){
        assert.equal(await page.locator('html').getAttribute('lang'),lang)
        for (const w of [320,390,600,920,1440]) await size(w)
        await page.locator('[data-code="SD5512"]').click()
        assert.equal(await copied(),labels[0])
        await click('copy')
        assert.equal(await copied(),labels.join('\n'))
        await click('prompt')
        const prompt = await copied()
        assert.ok(prompt.endsWith(labels.join('\n')))
        assert.ok(!prompt.includes('SD5413'))
        await page.locator('#more summary').click()
        await size(320)
        await page.locator('[data-code="SD5413"]').click()
        assert.equal(await copied(),'🌐 SD5413 Service Ecosystem')
        await page.locator('#more summary').click()
        await click('lang')
      }
      await page.evaluate(()=>{window.blockCopy=true})
      await click('copy')
      const fallback=page.locator('#manual')
      assert.equal(await fallback.inputValue(), labels.join('\n'))
      assert.ok(await fallback.evaluate(el=>el.selectionStart===0 && el.selectionEnd===el.value.length))
      await click('close')
      console.log('PASS chat titles, selected-only copy and prompt, alternatives, bilingual widths, clipboard fallback')
    }
    assert.deepEqual(unexpected,[])
    console.log('PASS offline picker, 29 subjects, 4 filters, 10 widths in both languages, selection, copy & fallback')
  } finally {await browser.close()}
}
check().catch(e=>{console.error(e);process.exitCode=1})
