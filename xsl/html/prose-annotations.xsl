<?xml version="1.0" encoding="UTF-8"?>
<!-- a transformation that just outputs the text using libprose.xsl, while apparatus go into web annotations embedded in the HTML header

-->
<xsl:package
  name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/prose-with-popups.xsl"
  package-version="1.0.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:map="http://www.w3.org/2005/xpath-functions/map"
  xmlns:i18n="http://scdh.wwu.de/transform/i18n#" xmlns:text="http://scdh.wwu.de/transform/text#"
  xmlns:html="http://scdh.wwu.de/transform/html#" xmlns:app="http://scdh.wwu.de/transform/app#"
  xmlns:seed="http://scdh.wwu.de/transform/seed#"
  xmlns:compat="http://scdh.wwu.de/transform/compat#"
  xmlns:pers="http://scdh.wwu.de/transform/person#"
  xmlns:place="http://scdh.wwu.de/transform/place#"
  xmlns:prose="http://scdh.wwu.de/transform/prose#"
  xmlns:annot="http://scdh.wwu.de/transform/annotation#" exclude-result-prefixes="#all"
  xpath-default-namespace="http://www.tei-c.org/ns/1.0" version="3.0" default-mode="prose">

  <xsl:output method="html" media-type="text/html" encoding="UTF-8"/>

  <!-- whether to use the HTML template from libhtml and make a full HTML file -->
  <xsl:param name="use-libhtml" as="xs:boolean" select="true()"/>

  <xsl:param name="default-language" as="xs:string" select="'en'"/>

  <xsl:param name="embed-annotations" as="xs:boolean" select="true()" required="false"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libi18n.xsl"
    package-version="0.1.0">
    <xsl:override>
      <xsl:variable name="i18n:default-language" as="xs:string" select="$default-language"/>
    </xsl:override>
  </xsl:use-package>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libannot.xsl"
    package-version="1.0.0"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/common/libentry2.xsl"
    package-version="1.0.0">
    <xsl:accept component="function" names="seed:note-based-apparatus-nodes-map#2"
      visibility="public"/>
    <xsl:accept component="variable" names="compat:*" visibility="hidden"/>
    <xsl:accept component="function" names="seed:shorten-lemma#1" visibility="hidden"/>
    <xsl:accept component="mode" names="*" visibility="public"/>
    <xsl:accept component="mode" names="seed:lemma-text-nodes" visibility="hidden"/>
  </xsl:use-package>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libapp2.xsl"
    package-version="1.0.0">
    <xsl:accept component="variable" names="compat:*" visibility="hidden"/>
    <xsl:accept component="*" names="*" visibility="public"/>
    <xsl:accept component="variable" names="app:static-class" visibility="final"/>
    <xsl:accept component="mode" names="seed:lemma-text-nodes" visibility="public"/>
    <xsl:accept component="function" names="app:entries-class-resolver#2" visibility="final"/>
  </xsl:use-package>

  <xsl:variable name="prose:apparatus-entries" as="map(*)*" visibility="public"
    select="app:apparatus-entries(/)"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libpers.xsl"
    package-version="1.0.0"/>

  <xsl:variable name="person-annotations" as="map(*)*" select="pers:entries(.)"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libplace.xsl"
    package-version="1.0.0"/>

  <xsl:variable name="place-annotations" as="map(*)*" select="place:entries(.)"/>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libtext.xsl"
    package-version="1.0.0">
    <xsl:accept component="*" names="*" visibility="hidden"/>
    <xsl:override>
      <xsl:variable name="text:text-wrapping" as="xs:boolean" select="true()"/>
      <xsl:variable name="text:class-resolvers" as="(function (node()) as xs:string*)*" select="(
        pers:class-resolver($person-annotations),
        place:class-resolver($place-annotations),
        app:entries-class-resolver($prose:apparatus-entries, $app:static-class)
        )"/>
    </xsl:override>
  </xsl:use-package>


  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libprose.xsl"
    package-version="1.0.0">
    <xsl:accept component="mode" names="*" visibility="public"/>

  </xsl:use-package>

  <xsl:use-package
    name="https://scdh.zivgitlabpages.uni-muenster.de/tei-processing/transform/xsl/html/libhtml.xsl"
    package-version="1.0.0">

    <xsl:accept component="mode" names="html:html" visibility="public"/>
    <xsl:accept component="template" names="html:*" visibility="public"/>
    <xsl:accept component="variable" names="*" visibility="public"/>

    <xsl:override>

      <xsl:template name="html:content">
        <xsl:call-template name="body"/>
      </xsl:template>

      <!--xsl:variable name="html:extra-js" as="xs:anyURI*"
        select="resolve-uri('sortable-table.js', static-base-uri())"/-->

      <xsl:template name="html:annotations">
        <xsl:if test="$embed-annotations">
          <xsl:call-template name="pers:script">
            <xsl:with-param name="entries" select="$person-annotations"/>
          </xsl:call-template>
          <xsl:call-template name="place:script">
            <xsl:with-param name="entries" select="$place-annotations"/>
          </xsl:call-template>
          <xsl:call-template name="annot:script">
            <xsl:with-param name="id" select="$annot:source || '#' || $app:static-class"/>
            <xsl:with-param name="label" select="'Critical Apparatus'"/>
            <xsl:with-param name="type" select="'CriticalApparatus'"/>
            <xsl:with-param name="annotations"
              select="$prose:apparatus-entries ! app:css-selector-apparatus(.)"/>
            <xsl:with-param name="class" select="'.' || $app:static-class"/>
          </xsl:call-template>
        </xsl:if>
      </xsl:template>


    </xsl:override>
  </xsl:use-package>

  <xsl:mode name="prose" on-no-match="shallow-skip" visibility="public"/>

  <!-- if parameter $use-libhtml is true, switch to html:html mode -->
  <xsl:template match="/" mode="prose">
    <xsl:choose>
      <xsl:when test="$use-libhtml">
        <xsl:apply-templates mode="html:html" select="root()"/>
      </xsl:when>
      <xsl:otherwise>
        <!-- how is app:popup-css passed into? -->
        <xsl:call-template name="body">
          <xsl:with-param name="context" select="//body"/>
        </xsl:call-template>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <xsl:template name="body">
    <xsl:param name="context" as="node()" select="." required="false"/>
    <section class="content">
      <xsl:apply-templates select="$context" mode="text:text"/>
    </section>
  </xsl:template>

</xsl:package>
