# The protection tools listed in the sidebar. Edit names and descriptions here.
class ProtectionTool
  attr_reader :name, :category, :summary, :caveat, :url, :articles

  def initialize(name:, category:, summary:, caveat:, url:, articles: [])
    @name, @category, @summary, @caveat, @url, @articles = name, category, summary, caveat, url, articles
  end

  def slug = name.parameterize
  alias_method :to_param, :slug

  # Which kind of file the AI test accepts for this tool, or nil when there is no test.
  def test_kind
    { "Text Protection" => :text, "Image Protection" => :image }[category]
  end

  def self.all = ALL
  def self.by_category = ALL.group_by(&:category)
  def self.find(slug) = ALL.find { |tool| tool.slug == slug } || raise(ActiveRecord::RecordNotFound)

  ALL = {
    "Text Protection" => [
      { name: "ShieldFont",
        summary: "A free, open-source web font. The page's code contains decoy words, and the font displays the real ones to human readers, so basic scrapers collect the wrong text.",
        caveat: "It doesn't stop screenshots or AI that reads the page as an image. Decoy text can also confuse screen readers and search engines. To see the difference, test the page's saved HTML and then a screenshot of it.",
        url: "https://github.com/isaqueseneda/shieldfont" },
      { name: "Sans AI",
        summary: "A typeface and Chrome extension from RMIT University. Text looks normal to people, but copying or scraping it produces unreadable characters.",
        caveat: "It targets bulk scrapers, not AI that looks at a picture of the page. It can also break copying, search and translation. Try both the copied text and a screenshot.",
        url: "https://www.rmit.edu.au/about/schools-colleges/media-and-communication/industry/sans-ai",
        articles: [
          { title: "The anti-AI font also blocks screen readers",
            source: "Brad Shroyer, Veteran Design, December 7, 2026",
            summary: "A one-sentence test of the Sans AI extension with a screen reader, VoiceOver on a Mac. Web mode was read as silence. Social mode came out garbled, with \"Room 204\" reaching the screen reader as \"mooR 402\". The author advises keeping the font off anything people must be able to read.",
            url: "https://www.veterandesign.com/notes/the-anti-ai-font-also-blocks-screen-readers" }
        ] }
    ],
    "Image Protection" => [
      { name: "Nightshade",
        summary: "Changes an image subtly so that AI models trained on it learn the wrong thing. It comes from the University of Chicago team behind Glaze.",
        caveat: "It affects models trained on the image, not an AI looking at it once. An accurate description in the AI test doesn't mean Nightshade failed.",
        url: "https://nightshade.cs.uchicago.edu/whatis.html" },
      { name: "Glaze",
        summary: "Adds small changes to artwork that make it harder for AI models to learn and copy the artist's style.",
        caveat: "It targets style copying during training, not an AI looking at the image once. An accurate description in the AI test doesn't mean Glaze failed.",
        url: "https://glaze.cs.uchicago.edu/" },
      { name: "PhotoGuard",
        summary: "An MIT research project that adds tiny changes to a photo to disrupt AI tools that try to edit it.",
        caveat: "It targets AI image editing, not image description, so the AI test can't show whether an edit would be blocked.",
        url: "https://github.com/MadryLab/photoguard" },
      { name: "ArtShield",
        summary: "Free web tools for artists. One adds an invisible watermark meant to make AI scrapers skip an image. Another checks whether your images appear in major training datasets.",
        caveat: "The watermark is a signal to scrapers that choose to check for it. It isn't meant to change what an AI sees in the image.",
        url: "https://artshield.io/" }
    ],
    "Personal Protection" => [
      { name: "TrackMeNot",
        summary: "A browser extension that hides your real web searches among randomly generated ones, making search profiling harder.",
        caveat: "It hides searches in noise. It doesn't block tracking.",
        url: "https://www.trackmenot.io/" },
      { name: "AdNauseam",
        summary: "A browser extension that blocks ads and also clicks them in the background, to muddy the profile advertisers build about you.",
        caveat: "It targets ad tracking, not AI models directly.",
        url: "https://adnauseam.io/" }
    ],
    "Audio Protection" => [
      { name: "HarmonyCloak",
        summary: "University of Tennessee research that adds noise people can't hear to music, so that generative AI models can't learn from it.",
        caveat: "This is a research project, and we haven't found a public download.",
        url: "https://www.eecs.utk.edu/lius-tool-makes-songs-unlearnable-ai" },
      { name: "HarmonyDagger",
        summary: "An open-source Python tool that adds noise shaped to be hard for people to hear, aimed at AI training and voice cloning.",
        caveat: "We haven't found an independent test of how well it works.",
        url: "https://github.com/jaschadub/harmonydagger" },
      { name: "AntiFake",
        summary: "Washington University in St. Louis research that alters a voice recording so AI voice cloners produce a voice that doesn't match.",
        caveat: "It was designed for short speech clips.",
        url: "https://github.com/WUSTL-CSPL/AntiFake" },
      { name: "SafeSpeech",
        summary: "A research tool, published at USENIX Security 2025, that adds subtle noise to a voice recording before you share it, to prevent convincing AI copies.",
        caveat: "It's research code that needs a GPU to run.",
        url: "https://github.com/wxzyd123/SafeSpeech" }
    ]
  }.flat_map { |category, tools| tools.map { |tool| new(category:, **tool) } }.freeze
end
