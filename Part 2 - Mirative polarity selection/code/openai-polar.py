
# -*- coding: utf-8 -*-
"""
Created on Sat Mar 30 21:35:57 2024

@author: Benjamin
"""
import numpy as np
import pandas as pd
import datetime as dt
from openai import OpenAI
client = OpenAI(
    api_key = '',
    organization='',
    project=''
    ) # add infor

df = pd.read_csv("stimuli_polar.csv") 

model = "" # pick model

def make_query(sentence_1, sentence_2, order="regular"):
    if order == "regular":
        query =  f"Please select the most natural continuation of the text from the multiple choice list. Respond with the text of your choice only.\nText: {sentence_1}\nChoice: Surprisingly, {sentence_2}\nChoice: Unsurprisingly, {sentence_2}"
    elif order == "reverse":
        query =  f"Please select the most natural continuation of the text from the multiple choice list. Respond with the text of your choice only.\nText: {sentence_1}\nChoice: Unsurprisingly, {sentence_2}\nChoice: Surprisingly, {sentence_2}"
    
    return query
    
def answer_row(row, model, order):
    
    if row["idx"] % 20 == 0:
        print(f"I am working! current_time: {dt.datetime.now()}")
    
    sentence_1 = row["sentence1"]
    sentence_2 = row["sentence2_uncap"]
    query = make_query(sentence_1, sentence_2, order)

    completion = client.chat.completions.create(
      model=model,
      max_tokens=5,
      seed = 42,
      logprobs = True,
      top_logprobs = 1,
      stop = ".",
      messages = [
          {"role": "system", "content": "You are a helpful assistant."},
          {"role": "user", "content": query},
          ]
    )

    return pd.Series({
      'response': completion.choices[0].message.content,
      'log_probs_json': completion.choices[0].logprobs,
      'top_response': completion.choices[0].logprobs.content[0].top_logprobs[0].token,
      'top_response_p': completion.choices[0].logprobs.content[0].top_logprobs[0].logprob
      })

def token_to_response(row):
    response = np.nan
    my_str = row["top_response"][:2]
    if my_str == "Su" or my_str == "su" or my_str == " S" or my_str == " s":
        response = "mir"
    if my_str == "Un" or my_str == "un" or my_str == " U" or my_str == " u":
        response = "anti"
    return response


df_regular = df.apply(lambda row: answer_row(row, model, order="regular"), axis=1)
df_regular.columns = ['text_response', 'logprobs_json', 'top_response', 'top_response_p']
df_regular = pd.concat([df, df_regular], axis=1)
df_regular['response'] = df_regular.apply(token_to_response, axis=1)
df_regular['is_response_correct'] = df_regular.apply(lambda row: 1 if row['response'] == row['correct_response'] else 0, axis=1)
df_regular['condition'] = "regular"

df_reverse = df.apply(lambda row: answer_row(row, model, order="reverse"), axis=1)
df_reverse.columns = ['text_response', 'logprobs_json', 'top_response', 'top_response_p']
df_reverse = pd.concat([df, df_reverse], axis=1)
df_reverse['response'] = df_reverse.apply(token_to_response, axis=1)
df_reverse['is_response_correct'] = df_reverse.apply(lambda row: 1 if row['response'] == row['correct_response'] else 0, axis=1)
df_reverse['condition'] = "reverse"

df_all = pd.concat((df_regular, df_reverse))
df_all["datetime"] = dt.datetime.now().strftime("%d-%m-%Y")
df_all['model'] = model

print(f"regular = {np.mean(df_regular['is_response_correct'])}")
print(f"reverse = {np.mean(df_reverse['is_response_correct'])}")

df_all.to_csv("", index = False) # save

