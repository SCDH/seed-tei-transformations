<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:map="http://www.w3.org/2005/xpath-functions/map"
    xmlns:array="http://www.w3.org/2005/xpath-functions/array"
    xmlns:test="http://scdh.wwu.de/transform/test#" exclude-result-prefixes="#all" version="3.0">

    <!-- returns the readings in the html apparatus output -->
    <xsl:function name="test:reading" as="element()*">
        <xsl:param name="context" as="item()*"/>
        <xsl:sequence select="$context//span[tokenize(@class) = 'reading']"/>
    </xsl:function>

    <!-- returns the annotation collection embedded in the context node -->
    <xsl:function name="test:get-annotations-by-type" as="map(xs:string, item()*)*">
        <xsl:param name="context" as="node()"/>
        <xsl:param name="type" as="xs:string"/>
        <xsl:sequence select="
                ($context/descendant-or-self::*:script[starts-with(@type, 'application/ld+json')] ! parse-json(.)) => filter(function ($x) {
                    map:get($x, 'type')[. = $type] => exists()
                })"/>
    </xsl:function>

    <!-- returns the annotation number n from a given annotation collection -->
    <xsl:function name="test:get-annotation" as="map(xs:string, item()*)?">
        <xsl:param name="collection" as="map(xs:string, item()*)"/>
        <xsl:param name="number" as="xs:integer"/>
        <xsl:sequence
            select="map:get($collection, 'first') => map:get('items') => array:get($number)"/>
    </xsl:function>

    <!-- returns the selector value of an annotation -->
    <xsl:function name="test:get-selector-value" as="xs:string?">
        <xsl:param name="annotation" as="map(xs:string, item()*)"/>
        <xsl:sequence
            select="map:get($annotation, 'target') => map:get('selector') => map:get('value')"/>
    </xsl:function>

    <!-- returns the descendants of the context, that have every CSS class assigned -->
    <xsl:function name="test:nodes-with-classes" as="node()*">
        <xsl:param name="context" as="node()"/>
        <xsl:param name="classes" as="xs:string+"/>
        <xsl:sequence select="
                $context/descendant-or-self::*[every $c in $classes
                    satisfies tokenize(@class) = $c]"/>
    </xsl:function>

</xsl:stylesheet>
